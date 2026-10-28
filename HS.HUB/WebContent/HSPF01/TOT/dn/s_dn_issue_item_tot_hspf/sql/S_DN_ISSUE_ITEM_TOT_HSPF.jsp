<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Path"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@ page import="java.util.Properties"%>
<%@ page import="javax.mail.Message"%>
<%@ page import="javax.mail.Session"%>
<%@ page import="javax.mail.Transport"%>
<%@ page import="javax.mail.internet.InternetAddress"%>
<%@ page import="javax.mail.internet.MimeMessage"%>
<%@ page import="javax.mail.internet.MimeBodyPart"%>
<%@ page import="javax.mail.internet.MimeMultipart"%>
<%@ page import="javax.mail.BodyPart"%>
<%@ page import="javax.mail.Multipart"%>

<%@ page import="java.io.BufferedReader"%>
<%@ page import="java.io.InputStreamReader"%>
<%@ page import="java.net.HttpURLConnection"%>
<%@ page import="java.net.URL"%>
<%@ page import="java.net.URLEncoder"%>

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="org.apache.commons.fileupload.FileItem"%>

<%@ page import="com.hsnetw.util.AES256Util" %>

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
		String V_YYYYMMDD = request.getParameter("V_YYYYMMDD") == null ? "" : request.getParameter("V_YYYYMMDD").toUpperCase().substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_PROHIBIT_YN = request.getParameter("V_PROHIBIT_YN") == null ? "" : request.getParameter("V_PROHIBIT_YN").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_DN_ISSUE_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMMDD);//V_YYYYMMDD
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM 
			cs.setString(6, V_PROHIBIT_YN);//V_PROHIBIT_YN 
			cs.setString(7, "");//V_REMARK
			cs.setString(8, "");//V_EXPIRE_DT
			cs.setString(9, "");//V_SEQ
			cs.setString(10, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(11);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("DEPT_CD", rs.getString("DEPT_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("ST_CMB_QTY", rs.getString("ST_CMB_QTY"));
				subObject.put("ST_HSN_QTY", rs.getString("ST_HSN_QTY"));
				subObject.put("DN_DAY_QTY", rs.getString("DN_DAY_QTY"));
				subObject.put("PROHIBIT_YN", rs.getString("PROHIBIT_YN"));
				subObject.put("DN_SUM_QTY", rs.getString("DN_SUM_QTY"));
				subObject.put("INSRT_DT", rs.getString("INSRT_DT"));
				subObject.put("EXPIRE_DT", rs.getString("EXPIRE_DT"));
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
						V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
						V_PROHIBIT_YN = hashMap.get("PROHIBIT_YN") == null ? "" : hashMap.get("PROHIBIT_YN").toString();
						String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
						String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
						String V_EXPIRE_DT = hashMap.get("EXPIRE_DT") == null ? "" : hashMap.get("EXPIRE_DT").toString().substring(0, 10);

						cs = conn.prepareCall("call USP_003_S_DN_ISSUE_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID 		
						cs.setString(2, V_TYPE);//V_TYPE
						cs.setString(3, "");//V_YYYYMMDD
						cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
						cs.setString(5, "");//V_ITEM_NM 
						cs.setString(6, V_PROHIBIT_YN);//V_PROHIBIT_YN 
						cs.setString(7, V_REMARK);//V_REMARK
						cs.setString(8, V_EXPIRE_DT);//V_EXPIRE_DT
						cs.setString(9, V_SEQ);//V_SEQ
						cs.setString(10, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
					}
				} else {
					JSONObject jsondata = JSONObject.fromObject(jsonData);
					V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
					V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
					V_PROHIBIT_YN = jsondata.get("PROHIBIT_YN") == null ? "" : jsondata.get("PROHIBIT_YN").toString();
					String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
					String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
					String V_EXPIRE_DT = jsondata.get("EXPIRE_DT") == null ? "" : jsondata.get("EXPIRE_DT").toString().substring(0, 10);

					cs = conn.prepareCall("call USP_003_S_DN_ISSUE_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_YYYYMMDD
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
					cs.setString(5, "");//V_ITEM_NM 
					cs.setString(6, V_PROHIBIT_YN);//V_PROHIBIT_YN 
					cs.setString(7, V_REMARK);//V_REMARK
					cs.setString(8, V_EXPIRE_DT);//V_EXPIRE_DT
					cs.setString(9, V_SEQ);//V_SEQ
					cs.setString(10, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
				
		} else if (V_TYPE.equals("MAIL_U")) {
			String V_SEQ = request.getParameter("V_SEQ") == null ? "" : request.getParameter("V_SEQ").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_S_DN_ISSUE_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "HSN");//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMMDD
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "N");//V_PROHIBIT_YN 
			cs.setString(7, "");//V_REMARK
			cs.setString(8, "");//V_EXPIRE_DT
			cs.setString(9, V_SEQ);//V_SEQ
			cs.setString(10, "MAIL");//V_USR_ID
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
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


