<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_HSNETWDB.jsp"%>

<%
	request.setCharacterEncoding("utf-8");
// 	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_YYYYMM = request.getParameter("V_DATE") == null ? "" : request.getParameter("V_DATE").replace("-", "").substring(0, 6);
		String V_OC_ID = request.getParameter("V_OC_ID") == null ? "" : request.getParameter("V_OC_ID").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_REMARK = request.getParameter("V_REMARK") == null ? "" : request.getParameter("V_REMARK").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
// 			cs = conn.prepareCall("call USP_003_M_OC_STOCK_TOT_HSPF(?,?,?,?,?,?,?,?)");
			e_cs = e_conn.prepareCall("{call USP_M_OC_STOCK_TOT_HSPF(?,?,?,?,?,?,?,?)}");
			e_cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			e_cs.setString(2, V_TYPE);//V_TYPE
			e_cs.setString(3, V_YYYYMM);//V_YYYYMM
			e_cs.setString(4, V_OC_ID);//V_OC_ID 
			e_cs.setString(5, V_ITEM_CD);//V_ITEM_CD 
			e_cs.setString(6, V_ITEM_NM);//V_ITEM_NM
			e_cs.setString(7, V_REMARK);//V_REMARK 		
			e_cs.setString(8, V_USR_ID);//V_USR_ID
// 			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
// 			cs.executeQuery();
// 			rs = (ResultSet) e_cs.getObject(8);
			e_rs = e_cs.executeQuery();

			while (e_rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", e_rs.getString("COMP_ID"));
				subObject.put("ITEM_CD", e_rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", e_rs.getString("ITEM_NM"));
				subObject.put("REMARK", e_rs.getString("REMARK"));
				subObject.put("CUR", e_rs.getString("CUR"));
				subObject.put("BF_QTY", e_rs.getString("BF_QTY"));
				subObject.put("BF_AMT", e_rs.getString("BF_AMT"));
				subObject.put("IN_QTY", e_rs.getString("IN_QTY"));
				subObject.put("IN_AMT", e_rs.getString("IN_AMT"));
				subObject.put("OUT_QTY", e_rs.getString("OUT_QTY"));
				subObject.put("OUT_AMT", e_rs.getString("OUT_AMT"));
				subObject.put("ST_QTY", e_rs.getString("ST_QTY"));
				subObject.put("ST_AMT", e_rs.getString("ST_AMT"));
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
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

		e.printStackTrace();
	} finally {
// 		if (cs != null) try {
// 			cs.close();
// 		} catch (SQLException ex) {}
// 		if (rs != null) try {
// 			rs.close();
// 		} catch (SQLException ex) {}
// 		if (stmt != null) try {
// 			stmt.close();
// 		} catch (SQLException ex) {}
// 		if (conn != null) try {
// 			conn.close();
// 		} catch (SQLException ex) {}
		
		//MSSQL
		if (e_cs != null) try {
			e_cs.close();
		} catch (SQLException ex) {}
		if (e_rs != null) try {
			e_rs.close();
		} catch (SQLException ex) {}
		if (e_stmt != null) try {
			e_stmt.close();
		} catch (SQLException ex) {}
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>


