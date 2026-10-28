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

	try {
		/* 고객사검색 */
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String W_POP_GL_NO = request.getParameter("W_POP_GL_NO") == null ? "" : request.getParameter("W_POP_GL_NO").toUpperCase();
		String W_POP_APP_MGM_NO = request.getParameter("W_POP_APP_MGM_NO") == null ? "" : request.getParameter("W_POP_APP_MGM_NO").toUpperCase();
		
		if(V_TYPE.equals("S")){
			cs = conn.prepareCall("call USP_A_GL_TO_APPROV(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, W_POP_GL_NO);//V_GL_NO
			cs.setString(3, "");//V_APPROV_TYPE
			cs.setString(4, "");//V_APPROV_STAT
			cs.setString(5, "");//V_USER_ID
			cs.setString(6, "");//V_APP_MGM_SEQ
			cs.setString(7, "");//V_APPROV_DIV
			cs.setString(8, "");//V_APPROV_USR_ID
			cs.setString(9, "");//V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("APP_MGM_NO", rs.getString("APP_MGM_NO"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("APPROV_USR_ID", rs.getString("APPROV_USR_ID"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if(V_TYPE.equals("USR")){
			String sql = "";
			sql += " SELECT USR_ID, USR_NM FROM Z_USR_INFO_HSPF ";
			sql += " WHERE USE_YN='Y' AND DEPT_CD = 'HSNA' ORDER BY USR_ID ";
			
			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("USR_ID", rs.getString("USR_ID"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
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
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					String V_APPROV_USR_ID = hashMap.get("APPROV_USR_ID") == null ? "" : hashMap.get("APPROV_USR_ID").toString();
					String V_USR_NM = hashMap.get("USR_NM") == null ? "" : hashMap.get("USR_NM").toString();

					cs = conn.prepareCall("call USP_A_GL_TO_APPROV(?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, W_POP_GL_NO);//V_GL_NO
					cs.setString(3, "TG");//V_APPROV_TYPE
					cs.setString(4, "");//V_APPROV_STAT
					cs.setString(5, V_USR_ID);//V_USER_ID
					cs.setString(6, V_SEQ);//V_APP_MGM_SEQ
					cs.setString(7, "");//V_APPROV_DIV
					cs.setString(8, V_APPROV_USR_ID);//V_APPROV_USR_ID
					cs.setString(9, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				String V_APPROV_USR_ID = jsondata.get("APPROV_USR_ID") == null ? "" : jsondata.get("APPROV_USR_ID").toString();
				String V_USR_NM = jsondata.get("USR_NM") == null ? "" : jsondata.get("USR_NM").toString();

				cs = conn.prepareCall("call USP_A_GL_TO_APPROV(?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, W_POP_GL_NO);//V_GL_NO
				cs.setString(3, "TG");//V_APPROV_TYPE
				cs.setString(4, "");//V_APPROV_STAT
				cs.setString(5, V_USR_ID);//V_USER_ID
				cs.setString(6, V_SEQ);//V_APP_MGM_SEQ
				cs.setString(7, "");//V_APPROV_DIV
				cs.setString(8, V_APPROV_USR_ID);//V_APPROV_USR_ID
				cs.setString(9, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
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

