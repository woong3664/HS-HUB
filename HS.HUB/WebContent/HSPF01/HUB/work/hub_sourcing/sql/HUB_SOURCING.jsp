<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	소싱센터 (기술팀) - 소싱요청 조회 / 등록 / 수정 / 삭제 / 승인요청 / 요청취소

	  프로시저 : USP_HUB_SRC_REQ_HSPF
	  V_TYPE   : S  S_ONE  I  U  D  SUBMIT  CANCEL

	  [기존 TOT 패턴과 달라진 점]
	    1) 신분(COMP_ID/USR_ID/ROLE_CD)은 HubContext.jsp 가 세션에서 확정한다.
	       화면이 보내는 동일 이름 파라미터는 무시한다.
	    2) 쓰기는 setAutoCommit(false) 로 열고 성공 시 한 번 commit, 실패 시 rollback.
	       기존 SYNC 루프는 중간 실패 시 앞 행만 반영되는 문제가 있었다.
	    3) store.sync() JSON 배치 대신 액션 단위 POST 를 쓴다.
	       상태 전이 업무라 셀 단위 일괄 편집이 맞지 않고, data 파라미터 문자열
	       치환/디코딩 과정에서 값이 깨지는 위험도 없앤다.
	    4) 예외는 스택트레이스를 클라이언트에 뿌리지 않고 업무 메시지만 내려준다.
--%>
<%
	request.setCharacterEncoding("utf-8");

	CallableStatement cs = null;
	ResultSet rs = null;
	boolean txStarted = false;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").trim().toUpperCase();

		/* 조회조건 */
		String V_SRC_NO    = request.getParameter("V_SRC_NO")    == null ? "" : request.getParameter("V_SRC_NO").trim();
		String V_STAT_CD   = request.getParameter("V_STAT_CD")   == null ? "" : request.getParameter("V_STAT_CD").trim();
		String V_CAT_CD    = request.getParameter("V_CAT_CD")    == null ? "" : request.getParameter("V_CAT_CD").trim();
		String V_KEYWORD   = request.getParameter("V_KEYWORD")   == null ? "" : request.getParameter("V_KEYWORD").trim();
		String V_DT_FR     = request.getParameter("V_DT_FR")     == null ? "" : request.getParameter("V_DT_FR").trim();
		String V_DT_TO     = request.getParameter("V_DT_TO")     == null ? "" : request.getParameter("V_DT_TO").trim();

		/*
			폐지된 조회조건. 프로시저 파라미터 자리만 유지한다.
			  V_URG_CD   긴급도   : 업무에서 사용하지 않기로 했다.
			  V_MINE_YN  내 요청만 : 화면의 그리드 컬럼 필터(요청자)로 대체했다.
			프로시저에서 파라미터를 빼면 JSP 와 동시에 배포해야 하므로
			시그니처는 그대로 두고 여기서 빈 값 / 'N' 으로 고정해 보낸다.
		*/
		String V_URG_CD    = "";
		String V_MINE_YN   = "N";

		/* 등록/수정 값 */
		String V_TITLE     = request.getParameter("V_TITLE")     == null ? "" : request.getParameter("V_TITLE").trim();
		String V_ITEM_CD   = request.getParameter("V_ITEM_CD")   == null ? "" : request.getParameter("V_ITEM_CD").trim();
		String V_ITEM_NM   = request.getParameter("V_ITEM_NM")   == null ? "" : request.getParameter("V_ITEM_NM").trim();
		String V_REQ_QTY   = request.getParameter("V_REQ_QTY")   == null ? "" : request.getParameter("V_REQ_QTY").trim();
		String V_UOM       = request.getParameter("V_UOM")       == null ? "" : request.getParameter("V_UOM").trim();
		String V_NEED_DT   = request.getParameter("V_NEED_DT")   == null ? "" : request.getParameter("V_NEED_DT").trim();
		String V_SPEC_DESC = request.getParameter("V_SPEC_DESC") == null ? "" : request.getParameter("V_SPEC_DESC").trim();
		String V_REMARK    = request.getParameter("V_REMARK")    == null ? "" : request.getParameter("V_REMARK").trim();
		String V_VER_TOKEN = request.getParameter("V_VER_TOKEN") == null ? "" : request.getParameter("V_VER_TOKEN").trim();

		/* 숫자 파라미터는 여기서 걸러 프로시저의 TO_NUMBER 가 터지지 않게 한다. */
		if (V_REQ_QTY.length() > 0 && !V_REQ_QTY.matches("^\\d{1,14}(\\.\\d{1,4})?$")) {
			throw new IllegalArgumentException("요청수량 형식이 올바르지 않습니다.");
		}

		/* 날짜 형식 검증. 틀린 값이 TO_DATE / TO_TIMESTAMP 로 넘어가면 원인 불명 오류가 된다. */
		V_NEED_DT = hubYmd(V_NEED_DT, "필요일자");
		V_DT_FR   = hubYmd(V_DT_FR,   "조회 시작일");
		V_DT_TO   = hubYmd(V_DT_TO,   "조회 종료일");

		boolean isRead = "S".equals(V_TYPE) || "S_ONE".equals(V_TYPE);

		if (!isRead) {
			conn.setAutoCommit(false);
			txStarted = true;
		}

		cs = conn.prepareCall("call USP_HUB_SRC_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
		cs.setString(1,  HUB_COMP_ID);
		cs.setString(2,  V_TYPE);
		cs.setString(3,  HUB_USR_ID);
		cs.setString(4,  HUB_ROLE_CD);
		cs.setString(5,  V_SRC_NO);
		cs.setString(6,  V_STAT_CD);
		cs.setString(7,  V_URG_CD);
		cs.setString(8,  V_CAT_CD);
		cs.setString(9,  V_KEYWORD);
		cs.setString(10, V_DT_FR);
		cs.setString(11, V_DT_TO);
		cs.setString(12, V_MINE_YN);
		cs.setString(13, V_TITLE);
		cs.setString(14, V_ITEM_CD);
		cs.setString(15, V_ITEM_NM);
		cs.setString(16, V_REQ_QTY);
		cs.setString(17, V_UOM);
		cs.setString(18, V_NEED_DT);
		cs.setString(19, V_SPEC_DESC);
		cs.setString(20, V_REMARK);
		cs.setString(21, HUB_DEPT_CD);
		cs.setString(22, V_VER_TOKEN);
		cs.registerOutParameter(23, java.sql.Types.VARCHAR);
		cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
		cs.execute();

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if (isRead) {
			rs = (ResultSet) cs.getObject(24);
			jsonArray = hubRsToJson(rs);
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else {
			conn.commit();
			String outNo = cs.getString(23);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			jsonObject.put("outNo", outNo == null ? "" : outNo);

			if ("I".equals(V_TYPE)) {
				jsonObject.put("message", "소싱요청 " + (outNo == null ? "" : outNo) + " 이(가) 등록되었습니다.");
			} else if ("U".equals(V_TYPE)) {
				jsonObject.put("message", "수정되었습니다.");
			} else if ("D".equals(V_TYPE)) {
				jsonObject.put("message", "삭제되었습니다.");
			} else if ("SUBMIT".equals(V_TYPE)) {
				jsonObject.put("message", "승인요청이 접수되었습니다.");
			} else if ("CANCEL".equals(V_TYPE)) {
				jsonObject.put("message", "승인요청이 취소되었습니다.");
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
		pw.print("{\"success\":false,\"message\":\"요청수량 형식이 올바르지 않습니다.\",\"resultList\":[]}");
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
