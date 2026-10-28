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
	String V_AG_CD = request.getParameter("V_AG_CD") == null ? "" : request.getParameter("V_AG_CD");
	String V_AG_NM = request.getParameter("V_AG_NM") == null ? "" : request.getParameter("V_AG_NM");
	String V_AG_SEQ = request.getParameter("V_AG_SEQ") == null ? "" : request.getParameter("V_AG_SEQ");
	String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
	String V_IU_USR_ID = request.getParameter("V_IU_USR_ID") == null ? "" : request.getParameter("V_IU_USR_ID").toUpperCase();
	String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
	String V_USR_NM = request.getParameter("V_USR_NM") == null ? "" : request.getParameter("V_USR_NM").toUpperCase();

	try {
		if(V_TYPE.equals("S")) {
			//Grid 조회
			cs = conn.prepareCall("call USP_B_AGNET_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			callProcedure(cs, V_COMP_ID, V_TYPE, V_AG_CD, V_AG_NM, V_AG_SEQ, V_BP_CD, V_IU_USR_ID, V_USR_ID);
			rs = (ResultSet)cs.getObject(9);
			while(rs.next()){
				subObject = new JSONObject();
				subObject.put("V_TYPE", "S");
				subObject.put("AG_CD", rs.getString("AG_CD"));
				subObject.put("AG_NM", rs.getString("AG_NM"));
				subObject.put("USR_ID", rs.getString("USR_ID"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
				
				jsonArray.add(subObject);
			}
		} else if(V_TYPE.equals("S1")) {
			//Grid1 조회
			cs = conn.prepareCall("call USP_B_AGNET_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			callProcedure(cs, V_COMP_ID, V_TYPE, V_AG_CD, V_AG_NM, V_AG_SEQ, V_BP_CD, V_IU_USR_ID, V_USR_ID);
			rs = (ResultSet)cs.getObject(9);
			while(rs.next()){
				subObject = new JSONObject();
				subObject.put("V_TYPE", "S");
				subObject.put("AG_CD", rs.getString("AG_CD"));
				subObject.put("AG_SEQ", rs.getString("AG_SEQ"));
				subObject.put("BP_CD", rs.getString("M_BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				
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
					V_AG_CD = hashMap.get("AG_CD") == null ? "" : hashMap.get("AG_CD").toString();
					V_AG_NM = hashMap.get("AG_NM") == null ? "" : hashMap.get("AG_NM").toString();
					V_IU_USR_ID = hashMap.get("USR_ID") == null ? "" : hashMap.get("USR_ID").toString();
					
					cs = conn.prepareCall("call USP_B_AGNET_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
					callProcedure(cs, V_COMP_ID, V_TYPE, V_AG_CD, V_AG_NM, V_AG_SEQ, V_BP_CD, V_IU_USR_ID, V_USR_ID);
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_AG_CD = jsondata.get("AG_CD") == null ? "" : jsondata.get("AG_CD").toString();
				V_AG_NM = jsondata.get("AG_NM") == null ? "" : jsondata.get("AG_NM").toString();
				V_IU_USR_ID = jsondata.get("USR_ID") == null ? "" : jsondata.get("USR_ID").toString();
				
				cs = conn.prepareCall("call USP_B_AGNET_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
				callProcedure(cs, V_COMP_ID, V_TYPE, V_AG_CD, V_AG_NM, V_AG_SEQ, V_BP_CD, V_IU_USR_ID, V_USR_ID);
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
					V_AG_CD = hashMap.get("AG_CD") == null ? "" : hashMap.get("AG_CD").toString();
					V_AG_SEQ = hashMap.get("AG_SEQ") == null ? "" : hashMap.get("AG_SEQ").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					
					cs = conn.prepareCall("call USP_B_AGNET_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
					callProcedure(cs, V_COMP_ID, V_TYPE, V_AG_CD, V_AG_NM, V_AG_SEQ, V_BP_CD, V_IU_USR_ID, V_USR_ID);
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_AG_CD = jsondata.get("AG_CD") == null ? "" : jsondata.get("AG_CD").toString();
				V_AG_SEQ = jsondata.get("AG_SEQ") == null ? "" : jsondata.get("AG_SEQ").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				
				cs = conn.prepareCall("call USP_B_AGNET_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
				callProcedure(cs, V_COMP_ID, V_TYPE, V_AG_CD, V_AG_NM, V_AG_SEQ, V_BP_CD, V_IU_USR_ID, V_USR_ID);
			}
		} else if (V_TYPE.equals("SP")) {
			String sql = "";
			sql += "SELECT A.USR_ID, A.USR_NM, B.ROLE_CD, B.ROLE_NM FROM Z_USR_INFO_HSPF A ";
			sql += "LEFT OUTER JOIN Z_ROLE_HSPF B ";
			sql += "	ON A.COMP_ID = B.COMP_ID ";
			sql += "	AND A.ROLE_CD = B.ROLE_CD ";
			sql += "WHERE A.USR_ID LIKE '%"+ V_USR_ID +"%' ";
			sql += "AND A.USR_NM LIKE '%"+ V_USR_NM +"%' ";
			sql += "ORDER BY A.USR_ID; ";
			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("USR_ID", rs.getString("USR_ID"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
				subObject.put("ROLE_CD", rs.getString("ROLE_CD"));
				subObject.put("ROLE_NM", rs.getString("ROLE_NM"));
				jsonArray.add(subObject);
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
		System.out.println("======G_M_BL_IN_TOT_HSPF_ERROR=====");
		System.out.println("V_TYPE: " + V_TYPE);
		System.out.println("V_USR_ID: " + V_USR_ID);

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

		e.printStackTrace();
	} finally {
		if (cs != null)
			try {
				cs.close();
			} catch (SQLException ex) {
			}
		if (rs != null)
			try {
				rs.close();
			} catch (SQLException ex) {
			}
		if (stmt != null)
			try {
				stmt.close();
			} catch (SQLException ex) {
			}
		if (conn != null)
			try {
				conn.close();
			} catch (SQLException ex) {
			}
	}
%>

<%!
	void callProcedure(CallableStatement cs, String V_COMP_ID, String V_TYPE, String V_AG_CD, String V_AG_NM, String V_AG_SEQ, String V_BP_CD, String V_IU_USR_ID, String V_USR_ID) throws Exception{
		cs.setString(1, V_COMP_ID);
        cs.setString(2, V_TYPE);
        cs.setString(3, V_AG_CD);
        cs.setString(4, V_AG_NM);
        cs.setString(5, V_AG_SEQ);
        cs.setString(6, V_BP_CD);
        cs.setString(7, V_IU_USR_ID);
        cs.setString(8, V_USR_ID);
		cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
		cs.executeQuery();
	}
%>