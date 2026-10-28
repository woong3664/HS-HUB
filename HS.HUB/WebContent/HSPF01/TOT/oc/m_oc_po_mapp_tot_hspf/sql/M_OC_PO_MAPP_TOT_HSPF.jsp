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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO").toUpperCase();
		String V_PUR_NO = request.getParameter("V_PUR_NO") == null ? "" : request.getParameter("V_PUR_NO").toUpperCase();

		if (V_TYPE.equals("SL")) {
			cs = conn.prepareCall("call USP_003_M_OC_PO_MAPP_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_INV_NO);//V_INV_NO
			cs.setString(4, V_PUR_NO);//V_PUR_NO
			cs.setString(5, "");//V_PUR_SEQ
			cs.setString(6, "");//V_PO_NO
			cs.setString(7, "");//V_PO_SEQ
			cs.setString(8, "");//V_TMP
			cs.setString(9, "");//V_TMP1
			cs.setString(10, "");//V_TMP2
			cs.setString(11, "");//V_TMP3
			cs.setString(12, "");//V_TMP4
			cs.setString(13, "");//V_TMP5
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
				subObject.put("PUR_QTY", rs.getString("PUR_QTY"));
// 				subObject.put("MAPP_QTY", rs.getString("MAPP_QTY"));
// 				subObject.put("MAPP_YN", rs.getString("MAPP_YN"));
				subObject.put("PUR_NO", rs.getString("PUR_NO"));
				subObject.put("PUR_SEQ", rs.getString("PUR_SEQ"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SR")) {
			cs = conn.prepareCall("call USP_003_M_OC_PO_MAPP_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_INV_NO
			cs.setString(4, V_PUR_NO);//V_PUR_NO
			cs.setString(5, "");//V_PUR_SEQ
			cs.setString(6, "");//V_PO_NO
			cs.setString(7, "");//V_PO_SEQ
			cs.setString(8, "");//V_TMP
			cs.setString(9, "");//V_TMP1
			cs.setString(10, "");//V_TMP2
			cs.setString(11, "");//V_TMP3
			cs.setString(12, "");//V_TMP4
			cs.setString(13, "");//V_TMP5
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PUR_QTY", rs.getString("PUR_QTY"));
// 				subObject.put("MAPP_QTY", rs.getString("MAPP_QTY"));
// 				subObject.put("MAPP_YN", rs.getString("MAPP_YN"));
				subObject.put("PUR_NO", rs.getString("PUR_NO"));
				subObject.put("PUR_SEQ", rs.getString("PUR_SEQ"));
				jsonArray.add(subObject);
			}
			
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("MAPP")) {

			cs = conn.prepareCall("call USP_003_M_OC_PO_MAPP_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_INV_NO);//V_INV_NO
			cs.setString(4, V_PUR_NO);//V_PUR_NO
			cs.setString(5, "");//V_PUR_SEQ
			cs.setString(6, "");//V_PO_NO
			cs.setString(7, "");//V_PO_SEQ
			cs.setString(8, "");//V_TMP
			cs.setString(9, "");//V_TMP1
			cs.setString(10, "");//V_TMP2
			cs.setString(11, "");//V_TMP3
			cs.setString(12, "");//V_TMP4
			cs.setString(13, "");//V_TMP5
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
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


