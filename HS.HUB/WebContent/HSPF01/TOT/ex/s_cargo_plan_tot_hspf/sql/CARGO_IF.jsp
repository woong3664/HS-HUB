<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.parser.JSONParser"%>
<%@page import="org.json.simple.parser.ParseException"%>
<%@page import="java.util.Enumeration"%>
<%@page import="java.util.Base64"%>
<%@page import="java.net.*"%>
<%@page import="java.io.*"%>
<%@page import="java.nio.charset.Charset"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.sql.*"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Path"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@ page import="java.util.*"%>

<%@ page import="java.io.BufferedReader"%>
<%@ page import="java.io.InputStreamReader"%>
<%@ page import="java.net.URL"%>
<%@ page import="java.io.IOException"%>
<%@ page import="javax.net.ssl.HttpsURLConnection"%>
<%@ page import="javax.xml.parsers.DocumentBuilder"%>
<%@ page import="javax.xml.parsers.DocumentBuilderFactory"%>
<%@ page import="javax.xml.parsers.ParserConfigurationException"%>
<%@ page import="org.w3c.dom.Document"%>
<%@ page import="org.w3c.dom.NodeList"%>
<%@ page import="org.w3c.dom.Node"%>
<%@ page import="org.w3c.dom.Element"%>
<%@ page import="org.xml.sax.SAXException"%>
<%@ page import="java.nio.charset.StandardCharsets"%>

<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%
	ResultSet rs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	HttpsURLConnection connection = null;
	
	try {
		String apiBaseUrl = "https://api.cargo-planner.com/api/2/holds/";
		String token = "db69104c40561e3ef46556681d7e22b48cfd43d3";

		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN").toUpperCase();
		String V_LOAD_TYPE = request.getParameter("V_LOAD_TYPE") == null ? "" : request.getParameter("V_LOAD_TYPE").toUpperCase();

		if (V_MAIN_SERVER_YN.equals("Y")) {
			StringBuilder qs = new StringBuilder();

			if (V_LOAD_TYPE != null && V_LOAD_TYPE.trim().length() > 0) {
				qs.append(qs.length() == 0 ? "?" : "&");
				qs.append("base_type=").append(URLEncoder.encode(V_LOAD_TYPE.trim(), "UTF-8"));
			}

			String finalUrl = apiBaseUrl + qs.toString();

			int httpStatus = -1;
			String responseText = "";

			URL url = new URL(finalUrl);
			connection = (HttpsURLConnection) url.openConnection();

			connection.setRequestMethod("GET");
			connection.setDoInput(true);

			connection.setRequestProperty("Content-Type", "application/json");
			connection.setRequestProperty("Authorization", "Token " + token);

			httpStatus = connection.getResponseCode();

			InputStream is = (httpStatus >= 200 && httpStatus < 300) ? connection.getInputStream() : connection.getErrorStream();

			StringBuilder sb = new StringBuilder();
			try (BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {
				String line;
				while ((line = br.readLine()) != null) {
					sb.append(line);
				}
			}
			responseText = sb.toString();
			response.setStatus(httpStatus);

			JSONParser parser = new JSONParser();
			JSONObject jsonObj = (JSONObject) parser.parse(responseText);

			JSONArray results = (JSONArray) jsonObj.get("results");
			//System.out.println(V_LOAD_TYPE + "--------------------------------");

			if (results != null) {
				for (int i = 0; i < results.size(); i++) {
					JSONObject row = (JSONObject) results.get(i);

					Object idObj = row.get("id");
					Object nameObj = row.get("name");
					Object basetypeObj = row.get("base_type");

					//System.out.println(idObj + "," + nameObj + "," + basetypeObj);
					subObject = new JSONObject();

					subObject.put("DTL_CD", idObj.toString());
					subObject.put("DTL_NM", nameObj.toString());
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				System.out.println("results 배열이 없습니다.<br/>");
				System.out.print(responseText);
			}
		} else {
			String sql = " SELECT DTL_CD, DTL_NM FROM B_DTL_INFO WHERE DTL_NM_ENG='" + V_LOAD_TYPE + "' ";
			sql += " AND MAST_CD = 'HLD1' AND COMP_ID = 'HSN' ";
			sql += " ORDER BY DTL_CD ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();

				subObject.put("DTL_CD", rs.getString("DTL_CD"));
				subObject.put("DTL_NM", rs.getString("DTL_NM"));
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
		response.setStatus(500);
		JSONObject err = new JSONObject();
		err.put("message", "장비라이브러리 조회 API 호출 중 오류");
		err.put("detail", e.toString());
		System.out.print(err.toJSONString());

	} finally {
		if (pstmt != null) try {
			pstmt.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
		if (connection != null) connection.disconnect();
	}
%>