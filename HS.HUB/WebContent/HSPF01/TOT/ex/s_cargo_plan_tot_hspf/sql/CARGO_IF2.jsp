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
	request.setCharacterEncoding("utf-8");

	if (conn == null) {
		System.out.println("Tibero DBConnection Fail");
		System.exit(-1);
	}
	
	ResultSet rs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	
	int httpStatus = -1;
	String responseText = "";
	String iframeUrl = null;

	HttpURLConnection connection = null;

	try {

		String CARGO_PLANNER_TOKEN = "db69104c40561e3ef46556681d7e22b48cfd43d3";
		String API_URL = "https://api.cargo-planner.com/api/2/loadlist/create_and_calculate/";
		
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN").toUpperCase();
		String V_LOAD_NO = request.getParameter("V_LOAD_NO") == null ? "" : request.getParameter("V_LOAD_NO").toUpperCase();
		
		String LOAD_NM = "";
		String LEN_UNIT = "";
		String WGT_UNIT = "";
		String LOAD_TYPE = "";
		String CONT_TYPE = "";
		String PALLET_TYPE = "";
		String S_BP_CD = "";
		String ETD = "";
		String REMARK = "";
		
		String sql = " SELECT LOAD_NM,LEN_UNIT,WGT_UNIT,LOAD_TYPE,CONT_TYPE,PALLET_TYPE,S_BP_CD,ETD,REMARK FROM S_CARGO_PLAN_HDR_HSPF WHERE COMP_ID='" + V_COMP_ID + "' ";
		sql += " AND LOAD_NO = '" + V_LOAD_NO + "' ";

		rs = stmt.executeQuery(sql);

		if (rs.next()) {
			LOAD_NM = rs.getString("LOAD_NM");
			LEN_UNIT = rs.getString("LEN_UNIT");
			WGT_UNIT = rs.getString("WGT_UNIT");
			LOAD_TYPE = rs.getString("LOAD_TYPE");
			CONT_TYPE = rs.getString("CONT_TYPE");
			PALLET_TYPE = rs.getString("PALLET_TYPE");
			S_BP_CD = rs.getString("S_BP_CD");
			ETD = rs.getString("ETD");
			REMARK = rs.getString("REMARK");
		}

		//일단 파렛타이징 하려면...palletize true로 선택하고 container_type은 필수! 그래서 container type을 pallet 아이디로 선택하면 된다. pallet type은 굳이 작성 안해도 됨!
		//로드리스트 이름 겹치면 그냥 업데이트 치는듯 굳..

		String loadlistName = V_LOAD_NO;
		//read only : RO
		//read and write : RW
		String publicAccess = "RW";

		String lengthDim = LEN_UNIT.toUpperCase();
		String weightDim = WGT_UNIT.toUpperCase();

		//long containerId = 1L;
		//long payload = 20000L;
		long containerId = Long.parseLong(CONT_TYPE);
		long palletId = ((PALLET_TYPE == null || PALLET_TYPE.equals("") || PALLET_TYPE.equals("null")) ? 0L : Long.parseLong(PALLET_TYPE));

		/*String label1 = "product 1";
		long l1 = 37, w1 = 26, h1 = 18, wt1 = 10, qty1 = 60;

		String label2 = "product 2";
		long l2 = 50, w2 = 40, h2 = 50, wt2 = 40, qty2 = 3;*/

		JSONObject loadlist = new JSONObject();
		loadlist.put("name", loadlistName);
		loadlist.put("public_access", publicAccess);

		JSONObject containerType = new JSONObject();
		containerType.put("id", containerId);
		//containerType.put("payload", payload);

		JSONArray containerTypes = new JSONArray();
		containerTypes.add(containerType);
		
		JSONObject palletType = new JSONObject();
		JSONArray palletTypes = new JSONArray();
	
		if (palletId != 0L) {
			palletType.put("id", palletId);
			palletTypes.add(palletType);	
		}
		
		
		
		//settings부분 - 20260203 yjw
		JSONObject settings = new JSONObject();
		JSONObject secondarySettings = new JSONObject();
		secondarySettings.put("group_shipments", true);
		settings.put("secondary_settings", secondarySettings);
		//end - 20260203 yjw
		
		
		
		JSONArray items = new JSONArray();
		
		sql = " SELECT A.ITEM_CD,B.ITEM_NM,A.LEN,A.WIDTH,A.HEIGHT,A.WEIGHT,A.QTY,NVL(A.STK_YN,'N') STK_YN,NVL(A.BOT_ONLY_YN,'N') BOT_ONLY_YN,A.ROT_ORIEN,A.SHIP_ID FROM S_CARGO_PLAN_DTL_HSPF A LEFT OUTER JOIN B_ITEM_HSPF B ON A.COMP_ID = B.COMP_ID AND A.ITEM_CD = B.ITEM_CD ";
		sql += " WHERE A.COMP_ID='" + V_COMP_ID + "' AND A.LOAD_NO = '" + V_LOAD_NO + "' ";

		rs = stmt.executeQuery(sql);

		while (rs.next()) {
			JSONObject item = new JSONObject();
			item.put("sku", rs.getString("ITEM_CD"));
			item.put("label", rs.getString("ITEM_NM"));
			item.put("l", rs.getString("LEN"));
			item.put("w", rs.getString("WIDTH"));
			item.put("h", rs.getString("HEIGHT"));
			item.put("wt", rs.getString("WEIGHT"));
			item.put("qty", rs.getString("QTY"));
			if (LOAD_TYPE.equals("PALL") || (!LOAD_TYPE.equals("PALL") && palletId != 0L)) {
				item.put("palletize", true);
			}
			item.put("not_stackable", rs.getString("STK_YN").equals("Y") ? true : false);
			item.put("bottom_only", rs.getString("BOT_ONLY_YN").equals("Y") ? true : false);
			item.put("orientations", Integer.parseInt(rs.getString("ROT_ORIEN")));
			if (!rs.getString("SHIP_ID").equals("0")) {
				item.put("shipment_id", rs.getString("SHIP_ID"));
			}
			items.add(item);
		}

		JSONObject calculation = new JSONObject();
		calculation.put("length_dim", lengthDim);
		calculation.put("weight_dim", weightDim); // ✅ Python 예시에서 콤마 빠진 부분 보정
		calculation.put("container_types", containerTypes);
		if (palletId != 0L) {
			calculation.put("pallet_types", palletTypes);
		}
		calculation.put("items", items);
		calculation.put("settings", settings);

		JSONObject data = new JSONObject();
		data.put("loadlist", loadlist);
		data.put("calculation", calculation);

		String requestJson = data.toJSONString();

		URL url = new URL(API_URL);
		connection = (HttpURLConnection) url.openConnection();

		connection.setRequestMethod("POST");
		connection.setConnectTimeout(15000);
		connection.setReadTimeout(30000);

		connection.setRequestProperty("Content-Type", "application/json");
		connection.setRequestProperty("Authorization", "Token " + CARGO_PLANNER_TOKEN);

		connection.setDoOutput(true);

		try (OutputStream os = connection.getOutputStream()) {
			byte[] input = requestJson.getBytes(StandardCharsets.UTF_8);
			os.write(input);
			os.flush();
		}

		httpStatus = connection.getResponseCode();

		InputStream is = (httpStatus >= 200 && httpStatus < 300) ? connection.getInputStream() : connection.getErrorStream();

		if (is != null) {
			try (BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {
				StringBuilder sb = new StringBuilder();
				String line;
				while ((line = br.readLine()) != null)
					sb.append(line);
				responseText = sb.toString();
			}
		}

		if (httpStatus == 200 && responseText != null && responseText.trim().length() > 0) {
			JSONParser parser = new JSONParser();
			Object parsed = parser.parse(responseText);

			if (parsed instanceof JSONObject) {
				JSONObject respJson = (JSONObject) parsed;
				Object idObj = respJson.get("id");

				if (idObj != null) {
					iframeUrl = "https://app.cargo-planner.com/loadlist/" + idObj.toString() + "/";
					System.out.println("Result URL : " + iframeUrl);
				}
			}
		} else {
			//System.out.println("responseText : " + responseText);
			iframeUrl = responseText;
		}
		
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(iframeUrl);
		pw.flush();
		pw.close();

	} catch (Exception e) {
		responseText = "Exception: " + e.getClass().getName() + " / " + e.getMessage();
		System.out.println("ERROR : " + responseText);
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