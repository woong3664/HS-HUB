<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	화승HUB 코드 조회 (콤보박스 전용)

	  파라미터 : V_MAST_CD  코드그룹 (SRC_STAT/SRC_URG/SRC_CAT/INTRO_STAT/PROP_STAT/PROP_FILE)
	             V_ALL_YN   'Y' 이면 선두에 '전체'(T) 를 붙인다
	  응답     : { success, resultList:[{DTL_CD, DTL_NM, ATTR1}] }

	  기존 /HSPF01/common/sql/Combobox.jsp 를 확장하지 않고 분리했다.
	  그쪽은 600줄 if-else 에 문자열 연결 SQL 이라 HUB 코드를 얹으면 기존 코드체계와
	  섞이고 유지보수가 어려워진다. HUB 코드는 HUB_CODE_HSPF 만 본다.
--%>
<%
	request.setCharacterEncoding("utf-8");

	CallableStatement cs = null;
	ResultSet rs = null;

	try {
		String V_MAST_CD = request.getParameter("V_MAST_CD") == null ? "" : request.getParameter("V_MAST_CD").trim();
		String V_ALL_YN  = "Y".equals(request.getParameter("V_ALL_YN")) ? "Y" : "N";

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if (V_MAST_CD.length() == 0) {
			jsonObject.put("success", false);
			jsonObject.put("message", "코드그룹(V_MAST_CD)이 필요합니다.");
			jsonObject.put("resultList", jsonArray);
		} else {
			cs = conn.prepareCall("call USP_HUB_CODE_HSPF(?,?,?,?)");
			cs.setString(1, HUB_COMP_ID);
			cs.setString(2, V_MAST_CD);
			cs.setString(3, V_ALL_YN);
			cs.registerOutParameter(4, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			rs = (ResultSet) cs.getObject(4);
			while (rs.next()) {
				JSONObject subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("DTL_CD"));
				subObject.put("DTL_NM", rs.getString("DTL_NM"));
				subObject.put("ATTR1", rs.getString("ATTR1"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		}

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (Exception e) {
		e.printStackTrace();
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"코드 조회 중 오류가 발생했습니다.\",\"resultList\":[]}");
		pw.flush();
		pw.close();
	} finally {
		if (rs != null) try { rs.close(); } catch (SQLException ex) {}
		if (cs != null) try { cs.close(); } catch (SQLException ex) {}
		if (stmt != null) try { stmt.close(); } catch (SQLException ex) {}
		if (conn != null) try { conn.close(); } catch (SQLException ex) {}
	}
%>
