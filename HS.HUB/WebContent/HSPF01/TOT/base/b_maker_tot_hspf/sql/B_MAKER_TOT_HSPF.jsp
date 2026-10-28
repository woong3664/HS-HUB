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
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ page import="java.net.*"%>
<%@ page import="java.io.*"%>
<%@ page import="java.lang.reflect.InvocationTargetException"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.Map"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>


<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	
	String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
	String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
	String V_MK_CD = request.getParameter("V_MK_CD") == null ? "" : request.getParameter("V_MK_CD");
	String V_MK_NM = request.getParameter("V_MK_NM") == null ? "" : request.getParameter("V_MK_NM");
	String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

	try {
		if(V_TYPE.equals("S")) {
			//Grid 조회
			cs = conn.prepareCall("call USP_B_MAKER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
	        cs.setString(2, V_TYPE);
	        cs.setString(3, V_MK_CD);
	        cs.setString(4, V_MK_NM);
	        cs.setString(5, "");
	        cs.setString(6, "");
	        cs.setString(7, "");
	        cs.setString(8, "");
	        cs.setString(9, "");
	        cs.setString(10, "");
	        cs.setString(11, V_USR_ID);
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet)cs.getObject(12);
			
			while(rs.next()){
				subObject = new JSONObject();
				subObject.put("V_TYPE", "S");
				subObject.put("MK_CD", rs.getString("MK_CD"));
				subObject.put("MK_NM", rs.getString("MK_NM"));
				
				jsonArray.add(subObject);
			}
		} else if(V_TYPE.equals("S1")) {
			//Grid1 조회
			cs = conn.prepareCall("call USP_B_MAKER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
	        cs.setString(2, V_TYPE);
	        cs.setString(3, V_MK_CD);
	        cs.setString(4, V_MK_NM);
	        cs.setString(5, "");
	        cs.setString(6, "");
	        cs.setString(7, "");
	        cs.setString(8, "");
	        cs.setString(9, "");
	        cs.setString(10, "");
	        cs.setString(11, V_USR_ID);
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet)cs.getObject(12);
			
			while(rs.next()){
				subObject = new JSONObject();
				subObject.put("V_TYPE", "S");
				subObject.put("MK_CD", rs.getString("MK_CD"));
				subObject.put("MK_SEQ", rs.getString("MK_SEQ"));
				subObject.put("GROUP_TYPE_CD", rs.getString("GROUP_TYPE_CD"));
				subObject.put("STD_ITEM", rs.getString("STD_ITEM"));
				subObject.put("ITEM_GRADE", rs.getString("ITEM_GRADE"));
				
				jsonArray.add(subObject);
			}
		} else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			if (jsonData.lastIndexOf("},{") > 0) {
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);
				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_MK_CD = hashMap.get("MK_CD") == null ? "" : hashMap.get("MK_CD").toString();
					V_MK_NM = hashMap.get("MK_NM") == null ? "" : hashMap.get("MK_NM").toString();
					
					cs = conn.prepareCall("call USP_B_MAKER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);
			        cs.setString(2, V_TYPE);
			        cs.setString(3, V_MK_CD);
			        cs.setString(4, V_MK_NM);
			        cs.setString(5, "");
			        cs.setString(6, "");
			        cs.setString(7, "");
			        cs.setString(8, "");
			        cs.setString(9, "");
			        cs.setString(10, "");
			        cs.setString(11, V_USR_ID);
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_MK_CD = jsondata.get("MK_CD") == null ? "" : jsondata.get("MK_CD").toString();
				V_MK_NM = jsondata.get("MK_NM") == null ? "" : jsondata.get("MK_NM").toString();
				
				cs = conn.prepareCall("call USP_B_MAKER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);
		        cs.setString(2, V_TYPE);
		        cs.setString(3, V_MK_CD);
		        cs.setString(4, V_MK_NM);
		        cs.setString(5, "");
		        cs.setString(6, "");
		        cs.setString(7, "");
		        cs.setString(8, "");
		        cs.setString(9, "");
		        cs.setString(10, "");
		        cs.setString(11, V_USR_ID);
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
		} else if (V_TYPE.equals("SYNC1")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			if (jsonData.lastIndexOf("},{") > 0) {
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);
				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_MK_CD = hashMap.get("MK_CD") == null ? "" : hashMap.get("MK_CD").toString();
					String V_MK_SEQ = hashMap.get("MK_SEQ") == null ? "" : hashMap.get("MK_SEQ").toString();
					String V_GROUP_TYPE_CD = hashMap.get("GROUP_TYPE_CD") == null ? "" : hashMap.get("GROUP_TYPE_CD").toString().toUpperCase();
					String V_STD_ITEM = hashMap.get("STD_ITEM") == null ? "" : hashMap.get("STD_ITEM").toString().toUpperCase();
					String V_ITEM_GRADE = hashMap.get("ITEM_GRADE") == null ? "" : hashMap.get("ITEM_GRADE").toString().toUpperCase();
					
					cs = conn.prepareCall("call USP_B_MAKER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);
			        cs.setString(2, V_TYPE);
			        cs.setString(3, V_MK_CD);
			        cs.setString(4, V_MK_NM);
			        cs.setString(5, V_MK_SEQ);
			        cs.setString(6, V_GROUP_TYPE_CD);
			        cs.setString(7, V_STD_ITEM);
			        cs.setString(8, V_ITEM_GRADE);
			        cs.setString(9, "");
			        cs.setString(10, "");
			        cs.setString(11, V_USR_ID);
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_MK_CD = jsondata.get("MK_CD") == null ? "" : jsondata.get("MK_CD").toString();
				String V_MK_SEQ = jsondata.get("MK_SEQ") == null ? "" : jsondata.get("MK_SEQ").toString();
				String V_GROUP_TYPE_CD = jsondata.get("GROUP_TYPE_CD") == null ? "" : jsondata.get("GROUP_TYPE_CD").toString().toUpperCase();
				String V_STD_ITEM = jsondata.get("STD_ITEM") == null ? "" : jsondata.get("STD_ITEM").toString().toUpperCase();
				String V_ITEM_GRADE = jsondata.get("ITEM_GRADE") == null ? "" : jsondata.get("ITEM_GRADE").toString().toUpperCase();
				
				cs = conn.prepareCall("call USP_B_MAKER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);
		        cs.setString(2, V_TYPE);
		        cs.setString(3, V_MK_CD);
		        cs.setString(4, V_MK_NM);
		        cs.setString(5, V_MK_SEQ);
		        cs.setString(6, V_GROUP_TYPE_CD);
		        cs.setString(7, V_STD_ITEM);
		        cs.setString(8, V_ITEM_GRADE);
		        cs.setString(9, "");
		        cs.setString(10, "");
		        cs.setString(11, V_USR_ID);
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
		}
		jsonObject.put("success", true);
		jsonObject.put("resultList", jsonArray);
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();
	} catch (Exception e) {
		System.out.println("======B_MAKER_TOT_HSPF_ERROR=====");
		System.out.println("V_TYPE: " + V_TYPE);
		System.out.println("V_USR_ID: " + V_USR_ID);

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