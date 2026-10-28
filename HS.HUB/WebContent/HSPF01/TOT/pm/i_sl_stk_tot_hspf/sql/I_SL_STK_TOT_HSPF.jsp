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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_YYYYMMDD = request.getParameter("V_YYYYMMDD") == null ? "" : request.getParameter("V_YYYYMMDD").substring(0, 10);
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_I_SL_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_ITEM_CD			
			cs.setString(4, "");//V_SCM_SF_QTY			
			cs.setString(5, V_YYYYMMDD);//V_PARAM1			
			cs.setString(6, "");//V_PARAM2		
			cs.setString(7, "");//V_PARAM3			
			cs.setString(8, "");//V_PARAM4			
			cs.setString(9, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_GROUP_TYPE_NM", rs.getString("ITEM_GROUP_TYPE_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("RT_ST_AREA", rs.getString("RT_ST_AREA"));
				subObject.put("RT_ST_QTY", rs.getString("RT_ST_QTY"));
				subObject.put("DN_QTY_MON", rs.getString("DN_QTY_MON"));
				subObject.put("DN_QTY_DAY", rs.getString("DN_QTY_DAY"));
				subObject.put("CUR_ST_QTY", rs.getString("CUR_ST_QTY"));
				subObject.put("PO_QTY1", rs.getString("PO_QTY1"));
				subObject.put("PO_QTY2", rs.getString("PO_QTY2"));
				subObject.put("PO_QTY3", rs.getString("PO_QTY3"));
				subObject.put("PO_QTY4", rs.getString("PO_QTY4"));
				subObject.put("PLAN_PO_QTY", rs.getString("PLAN_PO_QTY"));
				subObject.put("PLAN_DN_QTY", rs.getString("PLAN_DN_QTY"));
				subObject.put("PLAN_STK_QTY", rs.getString("PLAN_STK_QTY"));
				subObject.put("PLAN_STK_AREA", rs.getString("PLAN_STK_AREA"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("STD_LAST_DAY", rs.getString("STD_LAST_DAY"));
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


