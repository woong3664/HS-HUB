<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	승인관리 (관리자/구매팀) - 소싱요청 승인/반려 및 공급사 소개요청

	  프로시저 : USP_HUB_APPR_HSPF
	  V_TYPE   : S        승인대기/처리이력 목록
	             S_INTRO  특정 소싱건의 소개요청 공급사 현황
	             S_BP     소개요청 대상 공급사 후보 (이미 요청한 곳은 제외)
	             APPROVE  승인
	             REJECT   반려 (의견 필수)
	             INTRO    공급사 소개요청  - V_BP_CD 에 콤마구분 다건 허용
	             INTRO_D  소개요청 취소

	  [소개요청 다건 처리]
	    공급사 N개를 한 트랜잭션에서 처리한다. 중간에 하나라도 실패하면 전체를
	    rollback 해서 "3곳 중 1곳만 요청됨" 같은 어중간한 상태를 만들지 않는다.
	    프로시저는 이미 요청된 공급사를 조용히 건너뛰므로(멱등) 재시도도 안전하다.
--%>
<%
	request.setCharacterEncoding("utf-8");

	CallableStatement cs = null;
	ResultSet rs = null;
	boolean txStarted = false;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").trim().toUpperCase();

		String V_SRC_NO    = request.getParameter("V_SRC_NO")    == null ? "" : request.getParameter("V_SRC_NO").trim();
		String V_BP_CD     = request.getParameter("V_BP_CD")     == null ? "" : request.getParameter("V_BP_CD").trim();
		String V_STAT_CD   = request.getParameter("V_STAT_CD")   == null ? "" : request.getParameter("V_STAT_CD").trim();
		String V_KEYWORD   = request.getParameter("V_KEYWORD")   == null ? "" : request.getParameter("V_KEYWORD").trim();

		/*
			긴급도 폐지. 업무에서 사용하지 않는다.
			프로시저 파라미터를 빼면 JSP 와 동시 배포해야 하므로
			시그니처는 그대로 두고 여기서 빈 값으로 고정해 보낸다(= 전체 조회).
		*/
		String V_URG_CD    = "";
		String V_DT_FR     = request.getParameter("V_DT_FR")     == null ? "" : request.getParameter("V_DT_FR").trim();
		String V_DT_TO     = request.getParameter("V_DT_TO")     == null ? "" : request.getParameter("V_DT_TO").trim();
		String V_COMMENT   = request.getParameter("V_COMMENT")   == null ? "" : request.getParameter("V_COMMENT").trim();
		String V_DUE_DT    = request.getParameter("V_DUE_DT")    == null ? "" : request.getParameter("V_DUE_DT").trim();
		String V_VER_TOKEN = request.getParameter("V_VER_TOKEN") == null ? "" : request.getParameter("V_VER_TOKEN").trim();

		/* 날짜 형식 검증. 틀린 값이 TO_DATE / TO_TIMESTAMP 로 넘어가면 원인 불명 오류가 된다. */
		V_DT_FR  = hubYmd(V_DT_FR,  "조회 시작일");
		V_DT_TO  = hubYmd(V_DT_TO,  "조회 종료일");
		V_DUE_DT = hubYmd(V_DUE_DT, "회신 기한");

		boolean isRead = "S".equals(V_TYPE) || "S_INTRO".equals(V_TYPE) || "S_BP".equals(V_TYPE);

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if (isRead) {
			cs = conn.prepareCall("call USP_HUB_APPR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1,  HUB_COMP_ID);
			cs.setString(2,  V_TYPE);
			cs.setString(3,  HUB_USR_ID);
			cs.setString(4,  HUB_ROLE_CD);
			cs.setString(5,  V_SRC_NO);
			cs.setString(6,  V_BP_CD);
			cs.setString(7,  V_STAT_CD);
			cs.setString(8,  V_URG_CD);
			cs.setString(9,  V_KEYWORD);
			cs.setString(10, V_DT_FR);
			cs.setString(11, V_DT_TO);
			cs.setString(12, V_COMMENT);
			cs.setString(13, V_DUE_DT);
			cs.setString(14, V_VER_TOKEN);
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			rs = (ResultSet) cs.getObject(15);
			jsonArray = hubRsToJson(rs);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

		} else {
			conn.setAutoCommit(false);
			txStarted = true;

			/* 소개요청은 공급사 다건. 그 외는 단건 처리. */
			String[] bpList;
			if ("INTRO".equals(V_TYPE)) {
				if (V_BP_CD.length() == 0) {
					throw new IllegalArgumentException("NO_BP");
				}
				bpList = V_BP_CD.split(",");
			} else {
				bpList = new String[] { V_BP_CD };
			}

			int done = 0;
			for (int i = 0; i < bpList.length; i++) {
				String bp = bpList[i] == null ? "" : bpList[i].trim();
				if ("INTRO".equals(V_TYPE) && bp.length() == 0) {
					continue;
				}

				cs = conn.prepareCall("call USP_HUB_APPR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1,  HUB_COMP_ID);
				cs.setString(2,  V_TYPE);
				cs.setString(3,  HUB_USR_ID);
				cs.setString(4,  HUB_ROLE_CD);
				cs.setString(5,  V_SRC_NO);
				cs.setString(6,  bp);
				cs.setString(7,  V_STAT_CD);
				cs.setString(8,  V_URG_CD);
				cs.setString(9,  V_KEYWORD);
				cs.setString(10, V_DT_FR);
				cs.setString(11, V_DT_TO);
				cs.setString(12, V_COMMENT);
				cs.setString(13, V_DUE_DT);
				/*
				 * 첫 호출만 낙관적 락을 검사한다.
				 * 두 번째 공급사부터는 앞선 INTRO 가 헤더의 UPDT_DT 를 이미 바꿨으므로
				 * 같은 토큰으로 검사하면 자기 자신 때문에 충돌로 잡힌다.
				 */
				cs.setString(14, i == 0 ? V_VER_TOKEN : "");
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.execute();
				cs.close();
				cs = null;
				done++;
			}

			conn.commit();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			if ("APPROVE".equals(V_TYPE)) {
				jsonObject.put("message", "승인 처리되었습니다.");
			} else if ("REJECT".equals(V_TYPE)) {
				jsonObject.put("message", "반려 처리되었습니다.");
			} else if ("INTRO".equals(V_TYPE)) {
				jsonObject.put("message", "공급사 " + done + "곳에 소개요청을 발송했습니다.");
			} else if ("INTRO_D".equals(V_TYPE)) {
				jsonObject.put("message", "소개요청이 취소되었습니다.");
			} else {
				jsonObject.put("message", "처리되었습니다.");
			}
		}

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (IllegalArgumentException ie) {
		if (txStarted && conn != null) try { conn.rollback(); } catch (SQLException ex) {}
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"소개요청 대상 공급사를 선택하세요.\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} catch (Exception e) {
		if (txStarted && conn != null) try { conn.rollback(); } catch (SQLException ex) {}
		e.printStackTrace();

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"" + hubJs(hubErrMsg(e)) + "\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} finally {
		if (rs != null) try { rs.close(); } catch (SQLException ex) {}
		if (cs != null) try { cs.close(); } catch (SQLException ex) {}
		if (stmt != null) try { stmt.close(); } catch (SQLException ex) {}
		if (conn != null) {
			try { if (txStarted) conn.setAutoCommit(true); } catch (SQLException ex) {}
			try { conn.close(); } catch (SQLException ex) {}
		}
	}
%>
