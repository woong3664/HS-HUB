<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="org.json.simple.parser.JSONParser"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.text.DateFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.util.Date"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_YYYYMMDD = request.getParameter("V_YYYYMMDD") == null ? "" : request.getParameter("V_YYYYMMDD").substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_GROUP_TYPE_CD = request.getParameter("V_GROUP_TYPE_CD") == null ? "" : request.getParameter("V_GROUP_TYPE_CD").toUpperCase();
		String CGP_NM = request.getParameter("CGP_NM") == null ? "" : request.getParameter("CGP_NM").toUpperCase();
		
		if(V_GROUP_TYPE_CD.equals("T")) {
			V_GROUP_TYPE_CD = "";
		}
		
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_I_STOCK_NON_TOT_HSPF(?,?,?,?,?,?)");
			cs.setString(1, V_YYYYMMDD);//V_YYYYMMDD
			cs.setString(2, V_ITEM_CD);//V_ITEM_CD
			cs.setString(3, V_ITEM_NM);//V_ITEM_NM
			cs.setString(4, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
			cs.setString(5, CGP_NM);//CGP_NM
			cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(6);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("NON_QTY", rs.getString("NON_QTY"));
				subObject.put("NON_AMT", rs.getString("NON_AMT"));
				/*subObject.put("CY_QTY", rs.getString("CY_QTY"));
				subObject.put("CY_AMT", rs.getString("CY_AMT")); */
				subObject.put("ST_QTY", rs.getString("ST_QTY"));
				subObject.put("ST_AMT", rs.getString("ST_AMT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		}

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (rs != null) try {
			rs.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
	}
	
%>

<%!
// 	void callProcedure(CallableStatement cs, String V_COMP_ID, String V_TYPE) throws Exception {

// 	}

%>


