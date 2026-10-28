<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	신규 제품 제안 현황 (공급사 / 구매팀 / 기술팀) - 조회 전용

	  프로시저 : USP_HUB_NP_PROP_HSPF
	  V_TYPE   : S_STAT  현황 목록 (작성중 제외. 공급사는 자사 건만)
	             S_HIST  특정 건의 처리 이력

	  [조회 전용]
	    현황 메뉴는 세 롤 모두에게 열려 있다. 같은 프로시저를 쓰지만
	    여기서는 조회 두 가지만 받는다. 쓰기 V_TYPE 은 프로시저까지 보내지 않는다.
	    (프로시저도 롤/공급사를 다시 검증하지만, 조회 메뉴가 쓰기 경로가 되지 않게 막는다)
--%>
<%
	request.setCharacterEncoding("utf-8");

	CallableStatement cs = null;
	ResultSet rs = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").trim().toUpperCase();

		if (!("S_STAT".equals(V_TYPE) || "S_HIST".equals(V_TYPE))) {
			throw new IllegalArgumentException("현황 화면은 조회만 할 수 있습니다.");
		}

		String V_NP_NO   = request.getParameter("V_NP_NO")   == null ? "" : request.getParameter("V_NP_NO").trim();
		String V_STAT_CD = request.getParameter("V_STAT_CD") == null ? "" : request.getParameter("V_STAT_CD").trim();
		String V_CAT_CD  = request.getParameter("V_CAT_CD")  == null ? "" : request.getParameter("V_CAT_CD").trim();
		String V_KEYWORD = request.getParameter("V_KEYWORD") == null ? "" : request.getParameter("V_KEYWORD").trim();
		String V_DT_FR   = request.getParameter("V_DT_FR")   == null ? "" : request.getParameter("V_DT_FR").trim();
		String V_DT_TO   = request.getParameter("V_DT_TO")   == null ? "" : request.getParameter("V_DT_TO").trim();

		V_DT_FR = hubYmd(V_DT_FR, "조회 시작일");
		V_DT_TO = hubYmd(V_DT_TO, "조회 종료일");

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
		/* 12 ~ 24 : 작성/수정 값 자리. 조회에서는 쓰지 않는다. */
		for (int i = 12; i <= 24; i++) {
			cs.setString(i, "");
		}
		cs.registerOutParameter(25, java.sql.Types.VARCHAR);
		cs.registerOutParameter(26, com.tmax.tibero.TbTypes.CURSOR);
		cs.execute();

		rs = (ResultSet) cs.getObject(26);
		JSONArray jsonArray = hubRsToJson(rs);

		JSONObject jsonObject = new JSONObject();
		jsonObject.put("success", true);
		jsonObject.put("resultList", jsonArray);

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (IllegalArgumentException ie) {
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"" + hubJs(ie.getMessage()) + "\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} catch (Exception e) {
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
		if (conn != null) try { conn.close(); } catch (SQLException ex) {}
	}
%>
