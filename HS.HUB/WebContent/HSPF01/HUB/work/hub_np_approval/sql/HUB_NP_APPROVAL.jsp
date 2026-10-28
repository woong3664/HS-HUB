<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	신규제품 승인 관리 (구매팀 접수 / 기술팀 승인)

	  프로시저 : USP_HUB_NP_APPR_HSPF
	  V_TYPE   : S        목록 (롤별 범위는 프로시저가 정한다)
	             RECEIVE  접수       (구매팀)
	             RETURN   미접수     (구매팀, 사유 필수)
	             APPROVE  승인       (기술팀)
	             REJECT   미승인     (기술팀, 사유 필수)

	  롤 판정은 세션에서 확정한 HUB_ROLE_CD 로만 한다. 화면 파라미터는 보지 않는다.
	  트랜잭션 / 예외 처리 규약은 hub_approval/sql/HUB_APPROVAL.jsp 와 같다.
--%>
<%
	request.setCharacterEncoding("utf-8");

	CallableStatement cs = null;
	ResultSet rs = null;
	boolean txStarted = false;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").trim().toUpperCase();

		String V_NP_NO     = request.getParameter("V_NP_NO")     == null ? "" : request.getParameter("V_NP_NO").trim();
		String V_STAT_CD   = request.getParameter("V_STAT_CD")   == null ? "" : request.getParameter("V_STAT_CD").trim();
		String V_KEYWORD   = request.getParameter("V_KEYWORD")   == null ? "" : request.getParameter("V_KEYWORD").trim();
		String V_DT_FR     = request.getParameter("V_DT_FR")     == null ? "" : request.getParameter("V_DT_FR").trim();
		String V_DT_TO     = request.getParameter("V_DT_TO")     == null ? "" : request.getParameter("V_DT_TO").trim();
		String V_COMMENT   = request.getParameter("V_COMMENT")   == null ? "" : request.getParameter("V_COMMENT").trim();
		String V_VER_TOKEN = request.getParameter("V_VER_TOKEN") == null ? "" : request.getParameter("V_VER_TOKEN").trim();

		V_DT_FR = hubYmd(V_DT_FR, "조회 시작일");
		V_DT_TO = hubYmd(V_DT_TO, "조회 종료일");

		boolean isRead = "S".equals(V_TYPE);

		if (!isRead) {
			conn.setAutoCommit(false);
			txStarted = true;
		}

		cs = conn.prepareCall("call USP_HUB_NP_APPR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
		cs.setString(1,  HUB_COMP_ID);
		cs.setString(2,  V_TYPE);
		cs.setString(3,  HUB_USR_ID);
		cs.setString(4,  HUB_ROLE_CD);
		cs.setString(5,  V_NP_NO);
		cs.setString(6,  V_STAT_CD);
		cs.setString(7,  V_KEYWORD);
		cs.setString(8,  V_DT_FR);
		cs.setString(9,  V_DT_TO);
		cs.setString(10, V_COMMENT);
		cs.setString(11, V_VER_TOKEN);
		cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
		cs.execute();

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if (isRead) {
			rs = (ResultSet) cs.getObject(12);
			jsonArray = hubRsToJson(rs);
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else {
			conn.commit();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			if ("RECEIVE".equals(V_TYPE)) {
				jsonObject.put("message", "접수 처리되었습니다. 기술팀 승인 검토로 넘어갑니다.");
			} else if ("RETURN".equals(V_TYPE)) {
				jsonObject.put("message", "미접수 처리되었습니다.");
			} else if ("APPROVE".equals(V_TYPE)) {
				jsonObject.put("message", "승인 처리되었습니다.");
			} else if ("REJECT".equals(V_TYPE)) {
				jsonObject.put("message", "미승인 처리되었습니다.");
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
