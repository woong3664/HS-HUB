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
		String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").substring(0, 10);
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		
		if (V_TYPE.equals("S0")) {
			cs = conn.prepareCall("call USP_003_I_SL_STOCK_AREA_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMMDD);//V_BAS_DT
			cs.setString(4, "");//V_FROM_DT
			cs.setString(5, "");//V_TO_DT
			cs.setString(6, "");//V_ITEM_GROUP_TYPE_CD
			cs.setString(7, "");//V_PARAM1
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_GROUP_TYPE_NM", rs.getString("ITEM_GROUP_TYPE_NM"));
				subObject.put("RT_ST_QTY", rs.getString("RT_ST_QTY"));
				subObject.put("RT_ST_AREA", rs.getString("RT_ST_AREA"));
				subObject.put("CUR_ST_QTY", rs.getString("CUR_ST_QTY"));
				subObject.put("CUR_ST_AREA", rs.getString("CUR_ST_AREA"));
				subObject.put("IN_AVL_QTY", rs.getString("IN_AVL_QTY"));
				subObject.put("IN_AVL_AREA", rs.getString("IN_AVL_AREA"));
				subObject.put("EXTRA_QTY", rs.getString("EXTRA_QTY"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_I_SL_STOCK_AREA_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_BAS_DT
			cs.setString(4, V_FROM_DT);//V_FROM_DT
			cs.setString(5, V_TO_DT);//V_TO_DT
			cs.setString(6, "");//V_ITEM_GROUP_TYPE_CD
			cs.setString(7, "");//V_PARAM1
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_GROUP_TYPE_NM", rs.getString("ITEM_GROUP_TYPE_NM"));
				
				subObject.put("BF_3_01", rs.getString("BF_3_01"));	
				subObject.put("BF_3_02", rs.getString("BF_3_02"));
				subObject.put("BF_3_03", rs.getString("BF_3_03"));
				subObject.put("BF_3_04", rs.getString("BF_3_04"));
				subObject.put("BF_3_05", rs.getString("BF_3_05"));
				subObject.put("BF_3_06", rs.getString("BF_3_06"));
				subObject.put("BF_3_07", rs.getString("BF_3_07"));
				subObject.put("BF_3_08", rs.getString("BF_3_08"));
				subObject.put("BF_3_09", rs.getString("BF_3_09"));
				subObject.put("BF_3_10", rs.getString("BF_3_10"));
				subObject.put("BF_3_11", rs.getString("BF_3_11"));
				subObject.put("BF_3_12", rs.getString("BF_3_12"));
				
				subObject.put("BF_2_01", rs.getString("BF_2_01"));
				subObject.put("BF_2_02", rs.getString("BF_2_02"));
				subObject.put("BF_2_03", rs.getString("BF_2_03"));
				subObject.put("BF_2_04", rs.getString("BF_2_04"));
				subObject.put("BF_2_05", rs.getString("BF_2_05"));
				subObject.put("BF_2_06", rs.getString("BF_2_06"));
				subObject.put("BF_2_07", rs.getString("BF_2_07"));
				subObject.put("BF_2_08", rs.getString("BF_2_08"));
				subObject.put("BF_2_09", rs.getString("BF_2_09"));
				subObject.put("BF_2_10", rs.getString("BF_2_10"));
				subObject.put("BF_2_11", rs.getString("BF_2_11"));
				subObject.put("BF_2_12", rs.getString("BF_2_12"));

				subObject.put("BF_1_01", rs.getString("BF_1_01"));
				subObject.put("BF_1_02", rs.getString("BF_1_02"));
				subObject.put("BF_1_03", rs.getString("BF_1_03"));
				subObject.put("BF_1_04", rs.getString("BF_1_04"));
				subObject.put("BF_1_05", rs.getString("BF_1_05"));
				subObject.put("BF_1_06", rs.getString("BF_1_06"));
				subObject.put("BF_1_07", rs.getString("BF_1_07"));
				subObject.put("BF_1_08", rs.getString("BF_1_08"));
				subObject.put("BF_1_09", rs.getString("BF_1_09"));
				subObject.put("BF_1_10", rs.getString("BF_1_10"));
				subObject.put("BF_1_11", rs.getString("BF_1_11"));
				subObject.put("BF_1_12", rs.getString("BF_1_12"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S2")) {
			cs = conn.prepareCall("call USP_003_I_SL_STOCK_AREA_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_BAS_DT
			cs.setString(4, V_FROM_DT);//V_FROM_DT
			cs.setString(5, V_TO_DT);//V_TO_DT
			cs.setString(6, "");//V_ITEM_GROUP_TYPE_CD
			cs.setString(7, "");//V_PARAM1
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("ST_QTY", rs.getString("ST_QTY"));
				subObject.put("AVG_ST_QTY", rs.getString("AVG_ST_QTY"));
				subObject.put("DIF_ST_QTY", rs.getString("DIF_ST_QTY"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S4")) {
			cs = conn.prepareCall("call USP_003_I_SL_STOCK_AREA_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMMDD);//V_BAS_DT
			cs.setString(4, "");//V_FROM_DT
			cs.setString(5, "");//V_TO_DT
			cs.setString(6, "");//V_ITEM_GROUP_TYPE_CD
			cs.setString(7, "");//V_PARAM1
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_GROUP_TYPE_NM", rs.getString("ITEM_GROUP_TYPE_NM"));
				subObject.put("RT_ST_QTY", rs.getString("RT_ST_QTY"));
				subObject.put("RT_ST_AREA", rs.getString("RT_ST_AREA"));
				subObject.put("CUR_ST_QTY", rs.getString("CUR_ST_QTY"));
				subObject.put("CUR_ST_AREA", rs.getString("CUR_ST_AREA"));
				subObject.put("IN_AVL_QTY", rs.getString("IN_AVL_QTY"));
				subObject.put("IN_AVL_AREA", rs.getString("IN_AVL_AREA"));
				subObject.put("EXTRA_QTY", rs.getString("EXTRA_QTY"));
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


