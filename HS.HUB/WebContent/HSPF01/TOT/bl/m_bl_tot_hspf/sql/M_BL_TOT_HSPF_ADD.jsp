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
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		/* String V_PO_NO = request.getParameter("PO_NO") == null ? "" : request.getParameter("PO_NO");
		String V_PO_SEQ = request.getParameter("PO_SEQ") == null ? "" : request.getParameter("PO_SEQ"); */

		if (V_TYPE.equals("ADD_SYNC")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String A_PO_NO = hashMap.get("A_PO_NO") == null ? "" : hashMap.get("A_PO_NO").toString();
					String A_PO_SEQ = hashMap.get("A_PO_SEQ") == null ? "" : hashMap.get("A_PO_SEQ").toString();
					String V_TOT_QTY = hashMap.get("V_TOT_QTY") == null ? "" : hashMap.get("V_TOT_QTY").toString();

					cs = conn.prepareCall("call USP_003_M_BL_TOT_HSPF_ADD(?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, A_PO_NO);//V_PO_NO
					cs.setString(4, A_PO_SEQ);//V_PO_SEQ
					cs.setString(5, V_TOT_QTY);//V_TOT_QTY
					cs.setString(6, "");//V_QTY
					cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {

				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				//V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String A_PO_NO = jsondata.get("A_PO_NO") == null ? "" : jsondata.get("A_PO_NO").toString();
				String A_PO_SEQ = jsondata.get("A_PO_SEQ") == null ? "" : jsondata.get("A_PO_SEQ").toString();
				String V_TOT_QTY = jsondata.get("V_TOT_QTY") == null ? "" : jsondata.get("V_TOT_QTY").toString();

				cs = conn.prepareCall("call USP_003_M_BL_TOT_HSPF_ADD(?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, A_PO_NO);//V_PO_NO
				cs.setString(4, A_PO_SEQ);//V_PO_SEQ
				cs.setString(5, V_TOT_QTY);//V_TOT_QTY
				cs.setString(6, "");//V_QTY
				cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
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


