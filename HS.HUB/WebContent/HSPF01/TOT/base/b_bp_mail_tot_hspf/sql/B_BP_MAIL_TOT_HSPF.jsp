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

<%@page import="java.net.*"%>
<%@page import="java.io.*"%>
<%@page import="java.lang.reflect.InvocationTargetException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Properties"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
	 		cs.setString(1, V_COMP_ID);//V_COMP_ID
	 		cs.setString(2, V_TYPE); //V_TYPE
	 		cs.setString(3, V_BP_CD);//V_BP_CD
	 		cs.setString(4, "");//V_BP_EMAIL
	 		cs.setString(5, "");//V_BP_NAME
	 		cs.setString(6, "");//V_SEND_TYPE
	 		cs.setString(7, V_USR_ID);//V_USR_ID
	 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
	 		cs.executeQuery();
	 		
	 		rs = (ResultSet) cs.getObject(8);
	 		while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_CD"));
				subObject.put("BP_EMAIL", rs.getString("BP_EMAIL"));
				subObject.put("BP_NAME", rs.getString("BP_NAME"));
				subObject.put("SEND_TYPE", rs.getString("SEND_TYPE"));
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
			cs = conn.prepareCall("call USP_B_H_BP_MAIL_TEMPLATE(?,?,?,?,?,?,?,?)");
	 		cs.setString(1, V_COMP_ID);//V_COMP_ID
	 		cs.setString(2, V_TYPE); //V_TYPE
	 		cs.setString(3, "");//V_SEQ
	 		cs.setString(4, "");//V_KIND
	 		cs.setString(5, "");//V_NAME
	 		cs.setString(6, "");//V_TEXT
	 		cs.setString(7, V_USR_ID);//V_USR_ID
	 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
	 		cs.executeQuery();
	 		
	 		rs = (ResultSet) cs.getObject(8);
	 		while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("KIND", rs.getString("KIND"));
				subObject.put("NAME", rs.getString("NAME"));
				subObject.put("TEXT", rs.getString("TEXT"));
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
			cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
	 		cs.setString(2, V_TYPE); //V_TYPE
	 		cs.setString(3, V_BP_CD);//V_BP_CD
	 		cs.setString(4, V_BP_CD);//V_BP_FORWARD
	 		cs.setString(5, "");//V_BP_EMAIL
	 		cs.setString(6, "");//V_BP_NAME
	 		cs.setString(7, "");//V_SEND_TYPE
	 		cs.setString(8, V_USR_ID);//V_USR_ID
	 		cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
	 		cs.executeQuery();
	 		
	 		rs = (ResultSet) cs.getObject(9);
	 		while (rs.next()) {
	 			subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_CD"));
				subObject.put("BP_FORWARD", rs.getString("BP_FORWARD"));
				subObject.put("BP_EMAIL", rs.getString("BP_EMAIL"));
				subObject.put("BP_NAME", rs.getString("BP_NAME"));
				subObject.put("SEND_TYPE", rs.getString("SEND_TYPE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("SYNC")) {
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
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_BP_EMAIL = hashMap.get("BP_EMAIL") == null ? "" : hashMap.get("BP_EMAIL").toString();
					String V_BP_NAME = hashMap.get("BP_NAME") == null ? "" : hashMap.get("BP_NAME").toString();
					String V_SEND_TYPE = hashMap.get("SEND_TYPE") == null ? "" : hashMap.get("SEND_TYPE").toString();

					cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
			 		cs.setString(1, V_COMP_ID);//V_COMP_ID
			 		cs.setString(2, V_TYPE); //V_TYPE
			 		cs.setString(3, V_BP_CD);//V_BP_CD
			 		cs.setString(4, V_BP_EMAIL);//V_BP_EMAIL
			 		cs.setString(5, V_BP_NAME);//V_BP_NAME
			 		cs.setString(6, V_SEND_TYPE);//V_SEND_TYPE
			 		cs.setString(7, V_USR_ID);//V_USR_ID
			 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			 		cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_BP_EMAIL = jsondata.get("BP_EMAIL") == null ? "" : jsondata.get("BP_EMAIL").toString();
				String V_BP_NAME = jsondata.get("BP_NAME") == null ? "" : jsondata.get("BP_NAME").toString();
				String V_SEND_TYPE = jsondata.get("SEND_TYPE") == null ? "" : jsondata.get("SEND_TYPE").toString();
				
				cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
		 		cs.setString(1, V_COMP_ID);//V_COMP_ID
		 		cs.setString(2, V_TYPE); //V_TYPE
		 		cs.setString(3, V_BP_CD);//V_BP_CD
		 		cs.setString(4, V_BP_EMAIL);//V_BP_EMAIL
		 		cs.setString(5, V_BP_NAME);//V_BP_NAME
		 		cs.setString(6, V_SEND_TYPE);//V_SEND_TYPE
		 		cs.setString(7, V_USR_ID);//V_USR_ID
		 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
		 		cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("SYNC1")) {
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
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					String V_KIND = hashMap.get("KIND") == null ? "" : hashMap.get("KIND").toString();
					String V_NAME = hashMap.get("NAME") == null ? "" : hashMap.get("NAME").toString();
					String V_TEXT = hashMap.get("TEXT") == null ? "" : hashMap.get("TEXT").toString();

					cs = conn.prepareCall("call USP_B_H_BP_MAIL_TEMPLATE(?,?,?,?,?,?,?,?)");
			 		cs.setString(1, V_COMP_ID);//V_COMP_ID
			 		cs.setString(2, V_TYPE); //V_TYPE
			 		cs.setString(3, V_SEQ);//V_SEQ
			 		cs.setString(4, V_KIND);//V_KIND
			 		cs.setString(5, V_NAME);//V_NAME
			 		cs.setString(6, V_TEXT);//V_TEXT
			 		cs.setString(7, V_USR_ID);//V_USR_ID
			 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			 		cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				String V_KIND = jsondata.get("KIND") == null ? "" : jsondata.get("KIND").toString();
				String V_NAME = jsondata.get("NAME") == null ? "" : jsondata.get("NAME").toString();
				String V_TEXT = jsondata.get("TEXT") == null ? "" : jsondata.get("TEXT").toString();

				cs = conn.prepareCall("call USP_B_H_BP_MAIL_TEMPLATE(?,?,?,?,?,?,?,?)");
		 		cs.setString(1, V_COMP_ID);//V_COMP_ID
		 		cs.setString(2, V_TYPE); //V_TYPE
		 		cs.setString(3, V_SEQ);//V_SEQ
		 		cs.setString(4, V_KIND);//V_KIND
		 		cs.setString(5, V_NAME);//V_NAME
		 		cs.setString(6, V_TEXT);//V_TEXT
		 		cs.setString(7, V_USR_ID);//V_USR_ID
		 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
		 		cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
			
		}
			
		else if (V_TYPE.equals("SYNC2")) {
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
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_BP_FORWARD = hashMap.get("BP_FORWARD") == null ? "" : hashMap.get("BP_FORWARD").toString();
					String V_BP_EMAIL = hashMap.get("BP_EMAIL") == null ? "" : hashMap.get("BP_EMAIL").toString();
					String V_BP_NAME = hashMap.get("BP_NAME") == null ? "" : hashMap.get("BP_NAME").toString();
					String V_SEND_TYPE = hashMap.get("SEND_TYPE") == null ? "" : hashMap.get("SEND_TYPE").toString();

					cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
			 		cs.setString(1, V_COMP_ID);//V_COMP_ID
			 		cs.setString(2, V_TYPE); //V_TYPE
			 		cs.setString(3, V_BP_CD);//V_BP_CD
			 		cs.setString(4, V_BP_FORWARD);//V_BP_FORWARD
			 		cs.setString(5, V_BP_EMAIL);//V_BP_EMAIL
			 		cs.setString(6, V_BP_NAME);//V_BP_NAME
			 		cs.setString(7, V_SEND_TYPE);//V_SEND_TYPE
			 		cs.setString(8, V_USR_ID);//V_USR_ID
			 		cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			 		cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_BP_FORWARD = jsondata.get("BP_FORWARD") == null ? "" : jsondata.get("BP_FORWARD").toString();
				String V_BP_EMAIL = jsondata.get("BP_EMAIL") == null ? "" : jsondata.get("BP_EMAIL").toString();
				String V_BP_NAME = jsondata.get("BP_NAME") == null ? "" : jsondata.get("BP_NAME").toString();
				String V_SEND_TYPE = jsondata.get("SEND_TYPE") == null ? "" : jsondata.get("SEND_TYPE").toString();
				
				cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
		 		cs.setString(1, V_COMP_ID);//V_COMP_ID
		 		cs.setString(2, V_TYPE); //V_TYPE
		 		cs.setString(3, V_BP_CD);//V_BP_CD
		 		cs.setString(4, V_BP_FORWARD);//V_BP_FORWARD
		 		cs.setString(5, V_BP_EMAIL);//V_BP_EMAIL
		 		cs.setString(6, V_BP_NAME);//V_BP_NAME
		 		cs.setString(7, V_SEND_TYPE);//V_SEND_TYPE
		 		cs.setString(8, V_USR_ID);//V_USR_ID
		 		cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
		 		cs.executeQuery();
			}
			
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
		if (cs2 != null) try {
			cs2.close();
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


