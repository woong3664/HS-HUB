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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").replace("-", "").substring(0, 6);
		String V_SECTOR = request.getParameter("V_SECTOR") == null ? "" : request.getParameter("V_SECTOR").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_SEQ
			cs.setString(5, V_SECTOR);//V_SECTOR
			cs.setString(6, "");//V_MVMT_DT
			cs.setString(7, "");//V_ITEM_TYPE
			cs.setString(8, "");//V_ITEM_CD
			cs.setString(9, "");//V_ITEM_NM
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_CGP_NM
			cs.setString(12, "");//V_PLACE
			cs.setString(13, "");//V_CFM_YN
			cs.setString(14, "");//V_TMP1
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_TMP3
			cs.setString(17, "");//V_TMP4
			cs.setString(18, "");//V_TMP5
			cs.setString(19, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("SECTOR", rs.getString("SECTOR"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("CFM_YN", rs.getString("CFM_YN"));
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
			String V_UPLOAD_NO = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_SECTOR = hashMap.get("SECTOR") == null ? "" : hashMap.get("SECTOR").toString();
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					String V_MVMT_DT = hashMap.get("MVMT_DT") == null ? "" : hashMap.get("MVMT_DT").toString();
					String V_ITEM_TYPE = hashMap.get("ITEM_TYPE") == null ? "" : hashMap.get("ITEM_TYPE").toString();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
					
					cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_SEQ);//V_SEQ
					cs.setString(5, V_SECTOR);//V_SECTOR
					cs.setString(6, V_MVMT_DT);//V_MVMT_DT
					cs.setString(7, V_ITEM_TYPE);//V_ITEM_TYPE
					cs.setString(8, V_ITEM_CD);//V_ITEM_CD
					cs.setString(9, V_ITEM_NM);//V_ITEM_NM
					cs.setString(10, V_QTY);//V_QTY
					cs.setString(11, "");//V_CGP_NM
					cs.setString(12, "");//V_PLACE
					cs.setString(13, "");//V_CFM_YN
					cs.setString(14, "");//V_TMP1
					cs.setString(15, "");//V_TMP2
					cs.setString(16, "");//V_TMP3
					cs.setString(17, "");//V_TMP4
					cs.setString(18, "");//V_TMP5
					cs.setString(19, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_SECTOR = jsondata.get("SECTOR") == null ? "" : jsondata.get("SECTOR").toString();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				String V_MVMT_DT = jsondata.get("MVMT_DT") == null ? "" : jsondata.get("MVMT_DT").toString();
				String V_ITEM_TYPE = jsondata.get("ITEM_TYPE") == null ? "" : jsondata.get("ITEM_TYPE").toString();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				
				cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_SEQ);//V_SEQ
				cs.setString(5, V_SECTOR);//V_SECTOR
				cs.setString(6, V_MVMT_DT);//V_MVMT_DT
				cs.setString(7, V_ITEM_TYPE);//V_ITEM_TYPE
				cs.setString(8, V_ITEM_CD);//V_ITEM_CD
				cs.setString(9, V_ITEM_NM);//V_ITEM_NM
				cs.setString(10, V_QTY);//V_QTY
				cs.setString(11, "");//V_CGP_NM
				cs.setString(12, "");//V_PLACE
				cs.setString(13, "");//V_CFM_YN
				cs.setString(14, "");//V_TMP1
				cs.setString(15, "");//V_TMP2
				cs.setString(16, "");//V_TMP3
				cs.setString(17, "");//V_TMP4
				cs.setString(18, "");//V_TMP5
				cs.setString(19, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CFM")) {
			cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_SEQ
			cs.setString(5, "");//V_SECTOR
			cs.setString(6, "");//V_MVMT_DT
			cs.setString(7, "");//V_ITEM_TYPE
			cs.setString(8, "");//V_ITEM_CD
			cs.setString(9, "");//V_ITEM_NM
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_CGP_NM
			cs.setString(12, "");//V_PLACE
			cs.setString(13, "");//V_CFM_YN
			cs.setString(14, "");//V_TMP1
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_TMP3
			cs.setString(17, "");//V_TMP4
			cs.setString(18, "");//V_TMP5
			cs.setString(19, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
			
		} if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_SEQ
			cs.setString(5, V_SECTOR);//V_SECTOR
			cs.setString(6, "");//V_MVMT_DT
			cs.setString(7, "");//V_ITEM_TYPE
			cs.setString(8, "");//V_ITEM_CD
			cs.setString(9, "");//V_ITEM_NM
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_CGP_NM
			cs.setString(12, "");//V_PLACE
			cs.setString(13, "");//V_CFM_YN
			cs.setString(14, "");//V_TMP1
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_TMP3
			cs.setString(17, "");//V_TMP4
			cs.setString(18, "");//V_TMP5
			cs.setString(19, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("PLACE", rs.getString("PLACE"));
				subObject.put("SECTOR", rs.getString("SECTOR"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("START_DT", rs.getString("START_DT"));
				subObject.put("START_CGP", rs.getString("START_CGP"));
				subObject.put("END_DT", rs.getString("END_DT"));
				subObject.put("END_CGP", rs.getString("END_CGP"));
				subObject.put("CFM_YN", rs.getString("CFM_YN"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SYNC1")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };
			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			String V_UPLOAD_NO = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_SECTOR = hashMap.get("SECTOR") == null ? "" : hashMap.get("SECTOR").toString();
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					String V_PLACE = hashMap.get("PLACE") == null ? "" : hashMap.get("PLACE").toString();
					String V_CGP_NM = hashMap.get("CGP_NM") == null ? "" : hashMap.get("CGP_NM").toString();
					
					cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_SEQ);//V_SEQ
					cs.setString(5, V_SECTOR);//V_SECTOR
					cs.setString(6, "");//V_MVMT_DT
					cs.setString(7, "");//V_ITEM_TYPE
					cs.setString(8, "");//V_ITEM_CD
					cs.setString(9, "");//V_ITEM_NM
					cs.setString(10, "");//V_QTY
					cs.setString(11, V_CGP_NM);//V_CGP_NM
					cs.setString(12, V_PLACE);//V_PLACE
					cs.setString(13, "");//V_CFM_YN
					cs.setString(14, "");//V_TMP1
					cs.setString(15, "");//V_TMP2
					cs.setString(16, "");//V_TMP3
					cs.setString(17, "");//V_TMP4
					cs.setString(18, "");//V_TMP5
					cs.setString(19, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_SECTOR = jsondata.get("SECTOR") == null ? "" : jsondata.get("SECTOR").toString();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				String V_PLACE = jsondata.get("PLACE") == null ? "" : jsondata.get("PLACE").toString();
				String V_CGP_NM = jsondata.get("CGP_NM") == null ? "" : jsondata.get("CGP_NM").toString();
				
				cs = conn.prepareCall("call USP_003_I_STOCK_AUDIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_SEQ);//V_SEQ
				cs.setString(5, V_SECTOR);//V_SECTOR
				cs.setString(6, "");//V_MVMT_DT
				cs.setString(7, "");//V_ITEM_TYPE
				cs.setString(8, "");//V_ITEM_CD
				cs.setString(9, "");//V_ITEM_NM
				cs.setString(10, "");//V_QTY
				cs.setString(11, V_CGP_NM);//V_CGP_NM
				cs.setString(12, V_PLACE);//V_PLACE
				cs.setString(13, "");//V_CFM_YN
				cs.setString(14, "");//V_TMP1
				cs.setString(15, "");//V_TMP2
				cs.setString(16, "");//V_TMP3
				cs.setString(17, "");//V_TMP4
				cs.setString(18, "");//V_TMP5
				cs.setString(19, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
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

