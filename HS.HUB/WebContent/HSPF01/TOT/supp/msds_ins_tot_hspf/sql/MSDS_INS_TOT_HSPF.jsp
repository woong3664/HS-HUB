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
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_ITEM_TYPE = request.getParameter("V_ITEM_TYPE") == null ? "" : request.getParameter("V_ITEM_TYPE").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_MSDS_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BP_CD);//V_BP_CD			
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM 			
			cs.setString(6, "");//V_HCDG_CD 			
			cs.setString(7, "");//V_TMP1 
			cs.setString(8, "");//V_TMP2 
			cs.setString(9, V_ITEM_TYPE);//V_TMP3 
			cs.setString(10, "");//V_INSRT_DT_FR 
			cs.setString(11, "");//V_INSRT_DT_TO 
			cs.setString(12, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BP_ITEM_NM", rs.getString("BP_ITEM_NM"));
				subObject.put("HCDG_CD", rs.getString("HCDG_CD"));
				subObject.put("NEW_MAT_YN", rs.getString("NEW_MAT_YN"));
				subObject.put("RENEW_DT", rs.getString("RENEW_DT"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("MSDS_KR", rs.getString("MSDS_KR"));
				subObject.put("MSDS_EN", rs.getString("MSDS_EN"));
				subObject.put("TDS", rs.getString("TDS"));
				subObject.put("LOC", rs.getString("LOC"));
				subObject.put("SPEC", rs.getString("SPEC"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
				subObject.put("GROUP_TYPE_NM", rs.getString("GROUP_TYPE_NM"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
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

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_BP_ITEM_NM = hashMap.get("BP_ITEM_NM") == null ? "" : hashMap.get("BP_ITEM_NM").toString();
					String V_HCDG_CD = hashMap.get("HCDG_CD") == null ? "" : hashMap.get("HCDG_CD").toString();
					String V_NEW_MAT_YN = hashMap.get("NEW_MAT_YN") == null ? "" : hashMap.get("NEW_MAT_YN").toString();
					String V_RENEW_DT = hashMap.get("RENEW_DT") == null || hashMap.get("RENEW_DT").equals("null") ? "" : hashMap.get("RENEW_DT").toString().substring(0, 10);
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_003_MSDS_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD			
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(5, V_BP_ITEM_NM);//V_ITEM_NM 			
					cs.setString(6, V_HCDG_CD);//V_HCDG_CD 			
					cs.setString(7, V_NEW_MAT_YN);//V_NEW_MAT_YN 
					cs.setString(8, V_RENEW_DT);//V_RENEW_DT 
					cs.setString(9, V_REMARK);//V_REMARK 
					cs.setString(10, "");//V_INSRT_DT_FR 
					cs.setString(11, "");//V_INSRT_DT_TO 
					cs.setString(12, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_BP_ITEM_NM = jsondata.get("BP_ITEM_NM") == null ? "" : jsondata.get("BP_ITEM_NM").toString();
				String V_HCDG_CD = jsondata.get("HCDG_CD") == null ? "" : jsondata.get("HCDG_CD").toString();
				String V_NEW_MAT_YN = jsondata.get("NEW_MAT_YN") == null ? "" : jsondata.get("NEW_MAT_YN").toString();
				String V_RENEW_DT = jsondata.get("RENEW_DT") == null || jsondata.get("RENEW_DT").equals("null") ? "" : jsondata.get("RENEW_DT").toString().substring(0, 10);
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				
				cs = conn.prepareCall("call USP_003_MSDS_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BP_CD);//V_BP_CD			
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(5, V_BP_ITEM_NM);//V_ITEM_NM 			
				cs.setString(6, V_HCDG_CD);//V_HCDG_CD 			
				cs.setString(7, V_NEW_MAT_YN);//V_NEW_MAT_YN 
				cs.setString(8, V_RENEW_DT);//V_RENEW_DT 
				cs.setString(9, V_REMARK);//V_REMARK 
				cs.setString(10, "");//V_INSRT_DT_FR 
				cs.setString(11, "");//V_INSRT_DT_TO 
				cs.setString(12, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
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


