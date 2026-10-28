<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	신규 제품 제안 (공급사) - 조회 / 작성 / 수정 / 삭제 / 제출 / 제출취소

	  프로시저 : USP_HUB_NP_PROP_HSPF
	  V_TYPE   : S  I  U  D  SUBMIT  CANCEL
	             (S_STAT / S_HIST 는 현황 화면 sql/HUB_NP_STATUS.jsp 가 쓴다)

	  [보안]
	    공급사 구분과 BP_CD 는 세션에서 확정한 HUB_ROLE_CD / HUB_BP_CD 를 넘긴다.
	    화면이 V_MY_BP_CD 를 보내도 무시한다(HUB_PRODUCT.jsp 와 같은 규칙).

	  트랜잭션 / 예외 처리 규약은 hub_sourcing/sql/HUB_SOURCING.jsp 와 같다.
--%>
<%
	request.setCharacterEncoding("utf-8");

	CallableStatement cs = null;
	ResultSet rs = null;
	boolean txStarted = false;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").trim().toUpperCase();

		/* 이 엔드포인트가 받는 처리구분. 그 외는 프로시저까지 보내지 않는다. */
		if (!("S".equals(V_TYPE) || "I".equals(V_TYPE) || "U".equals(V_TYPE) || "D".equals(V_TYPE)
				|| "SUBMIT".equals(V_TYPE) || "CANCEL".equals(V_TYPE))) {
			throw new IllegalArgumentException("처리구분(V_TYPE)이 올바르지 않습니다.");
		}

		/* 조회조건 */
		String V_NP_NO      = request.getParameter("V_NP_NO")      == null ? "" : request.getParameter("V_NP_NO").trim();
		String V_STAT_CD    = request.getParameter("V_STAT_CD")    == null ? "" : request.getParameter("V_STAT_CD").trim();
		String V_CAT_CD     = request.getParameter("V_CAT_CD")     == null ? "" : request.getParameter("V_CAT_CD").trim();
		String V_KEYWORD    = request.getParameter("V_KEYWORD")    == null ? "" : request.getParameter("V_KEYWORD").trim();
		String V_DT_FR      = request.getParameter("V_DT_FR")      == null ? "" : request.getParameter("V_DT_FR").trim();
		String V_DT_TO      = request.getParameter("V_DT_TO")      == null ? "" : request.getParameter("V_DT_TO").trim();

		/* 작성/수정 값 */
		String V_PROD_NM    = request.getParameter("V_PROD_NM")    == null ? "" : request.getParameter("V_PROD_NM").trim();
		String V_MAKER      = request.getParameter("V_MAKER")      == null ? "" : request.getParameter("V_MAKER").trim();
		String V_ORIGIN     = request.getParameter("V_ORIGIN")     == null ? "" : request.getParameter("V_ORIGIN").trim();
		String V_MODEL_NO   = request.getParameter("V_MODEL_NO")   == null ? "" : request.getParameter("V_MODEL_NO").trim();
		String V_UNIT_PRC   = request.getParameter("V_UNIT_PRC")   == null ? "" : request.getParameter("V_UNIT_PRC").trim();
		String V_CURR_CD    = request.getParameter("V_CURR_CD")    == null ? "" : request.getParameter("V_CURR_CD").trim();
		String V_MOQ        = request.getParameter("V_MOQ")        == null ? "" : request.getParameter("V_MOQ").trim();
		String V_UOM        = request.getParameter("V_UOM")        == null ? "" : request.getParameter("V_UOM").trim();
		String V_LEAD_TIME  = request.getParameter("V_LEAD_TIME")  == null ? "" : request.getParameter("V_LEAD_TIME").trim();
		String V_PROD_DESC  = request.getParameter("V_PROD_DESC")  == null ? "" : request.getParameter("V_PROD_DESC").trim();
		String V_APPLY_DESC = request.getParameter("V_APPLY_DESC") == null ? "" : request.getParameter("V_APPLY_DESC").trim();
		String V_REMARK     = request.getParameter("V_REMARK")     == null ? "" : request.getParameter("V_REMARK").trim();
		String V_VER_TOKEN  = request.getParameter("V_VER_TOKEN")  == null ? "" : request.getParameter("V_VER_TOKEN").trim();

		/* 숫자 형식 검증. 프로시저의 TO_NUMBER 가 터지지 않게 앞에서 막는다. */
		if (V_UNIT_PRC.length() > 0 && !V_UNIT_PRC.matches("^\\d{1,14}(\\.\\d{1,4})?$")) {
			throw new IllegalArgumentException("단가 형식이 올바르지 않습니다.");
		}
		if (V_MOQ.length() > 0 && !V_MOQ.matches("^\\d{1,14}(\\.\\d{1,4})?$")) {
			throw new IllegalArgumentException("최소주문수량 형식이 올바르지 않습니다.");
		}
		if (V_LEAD_TIME.length() > 0 && !V_LEAD_TIME.matches("^\\d{1,5}$")) {
			throw new IllegalArgumentException("리드타임은 일 단위 정수로 입력하세요.");
		}
		/* 날짜 형식 검증 */
		V_DT_FR = hubYmd(V_DT_FR, "조회 시작일");
		V_DT_TO = hubYmd(V_DT_TO, "조회 종료일");

		boolean isRead = "S".equals(V_TYPE);

		if (!isRead) {
			conn.setAutoCommit(false);
			txStarted = true;
		}

		cs = conn.prepareCall("call USP_HUB_NP_PROP_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
		cs.setString(1,  HUB_COMP_ID);
		cs.setString(2,  V_TYPE);
		cs.setString(3,  HUB_USR_ID);
		cs.setString(4,  HUB_ROLE_CD);
		cs.setString(5,  HUB_BP_CD);
		cs.setString(6,  V_NP_NO);
		cs.setString(7,  V_STAT_CD);
		cs.setString(8,  V_CAT_CD);
		cs.setString(9,  V_KEYWORD);
		cs.setString(10, V_DT_FR);
		cs.setString(11, V_DT_TO);
		cs.setString(12, V_PROD_NM);
		cs.setString(13, V_MAKER);
		cs.setString(14, V_ORIGIN);
		cs.setString(15, V_MODEL_NO);
		cs.setString(16, V_UNIT_PRC);
		cs.setString(17, V_CURR_CD);
		cs.setString(18, V_MOQ);
		cs.setString(19, V_UOM);
		cs.setString(20, V_LEAD_TIME);
		cs.setString(21, V_PROD_DESC);
		cs.setString(22, V_APPLY_DESC);
		cs.setString(23, V_REMARK);
		cs.setString(24, V_VER_TOKEN);
		cs.registerOutParameter(25, java.sql.Types.VARCHAR);
		cs.registerOutParameter(26, com.tmax.tibero.TbTypes.CURSOR);
		cs.execute();

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if (isRead) {
			rs = (ResultSet) cs.getObject(26);
			jsonArray = hubRsToJson(rs);
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else {
			conn.commit();
			String outNo = cs.getString(25);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			jsonObject.put("outNo", outNo == null ? "" : outNo);

			if ("I".equals(V_TYPE)) {
				jsonObject.put("message", "신규 제품 제안 " + (outNo == null ? "" : outNo) + " 이(가) 저장되었습니다.");
			} else if ("U".equals(V_TYPE)) {
				jsonObject.put("message", "수정되었습니다.");
			} else if ("D".equals(V_TYPE)) {
				jsonObject.put("message", "삭제되었습니다.");
			} else if ("SUBMIT".equals(V_TYPE)) {
				jsonObject.put("message", "구매팀에 제출되었습니다.");
			} else if ("CANCEL".equals(V_TYPE)) {
				jsonObject.put("message", "제출이 취소되었습니다.");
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
		pw.print("{\"success\":false,\"message\":\"" + hubJs(ie.getMessage()) + "\",\"resultList\":[]}");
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
