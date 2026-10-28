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
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_ITEM_GROUP_TYPE = request.getParameter("V_ITEM_GROUP_TYPE") == null ? "" : request.getParameter("V_ITEM_GROUP_TYPE").toUpperCase();

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(6, "");//V_A_AMT			
			cs.setString(7, "");//V_B_AMT			
			cs.setString(8, "");//V_C_AMT			
			cs.setString(9, "");//V_D_AMT
			cs.setString(10, "");//V_E_AMT
			cs.setString(11, "");//V_F_AMT
			cs.setString(12, "");//V_G_AMT
			cs.setString(13, "");//V_H_AMT
			cs.setString(14, "");//V_J_AMT
			cs.setString(15, "");//V_QTY
			cs.setString(16, "");//V_PARAM1
			cs.setString(17, "");//V_PARAM2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(19);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("A_AMT", rs.getString("A_AMT"));
				subObject.put("B_AMT", rs.getString("B_AMT"));
				subObject.put("C_AMT", rs.getString("C_AMT"));
				subObject.put("D_AMT", rs.getString("D_AMT"));
				subObject.put("E_AMT", rs.getString("E_AMT"));
				subObject.put("F_AMT", rs.getString("F_AMT"));
				subObject.put("G_AMT", rs.getString("G_AMT"));
				subObject.put("H_AMT", rs.getString("H_AMT"));
				subObject.put("J_AMT", rs.getString("J_AMT"));
				subObject.put("TOTAL_AMT", rs.getString("TOTAL_AMT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("I1")) {
			String V_A_AMT = request.getParameter("V_A_AMT") == null ? "" : request.getParameter("V_A_AMT");
			String V_B_AMT = request.getParameter("V_B_AMT") == null ? "" : request.getParameter("V_B_AMT");
			String V_C_AMT = request.getParameter("V_C_AMT") == null ? "" : request.getParameter("V_C_AMT");
			String V_D_AMT = request.getParameter("V_D_AMT") == null ? "" : request.getParameter("V_D_AMT");
			String V_E_AMT = request.getParameter("V_E_AMT") == null ? "" : request.getParameter("V_E_AMT");
			String V_F_AMT = request.getParameter("V_F_AMT") == null ? "" : request.getParameter("V_F_AMT");
			String V_G_AMT = request.getParameter("V_G_AMT") == null ? "" : request.getParameter("V_G_AMT");
			String V_H_AMT = request.getParameter("V_H_AMT") == null ? "" : request.getParameter("V_H_AMT");
			String V_J_AMT = request.getParameter("V_J_AMT") == null ? "" : request.getParameter("V_J_AMT");
			
			cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_ITEM_NM			
			cs.setString(6, V_A_AMT);//V_A_AMT			
			cs.setString(7, V_B_AMT);//V_B_AMT			
			cs.setString(8, V_C_AMT);//V_C_AMT			
			cs.setString(9, V_D_AMT);//V_D_AMT
			cs.setString(10, V_E_AMT);//V_E_AMT
			cs.setString(11, V_F_AMT);//V_F_AMT
			cs.setString(12, V_G_AMT);//V_G_AMT
			cs.setString(13, V_H_AMT);//V_H_AMT
			cs.setString(14, V_J_AMT);//V_J_AMT
			cs.setString(15, "");//V_QTY
			cs.setString(16, "");//V_PARAM1
			cs.setString(17, "");//V_PARAM2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("S2")) {
			cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(6, "");//V_A_AMT			
			cs.setString(7, "");//V_B_AMT			
			cs.setString(8, "");//V_C_AMT			
			cs.setString(9, "");//V_D_AMT
			cs.setString(10, "");//V_E_AMT
			cs.setString(11, "");//V_F_AMT
			cs.setString(12, "");//V_G_AMT
			cs.setString(13, "");//V_H_AMT
			cs.setString(14, "");//V_J_AMT
			cs.setString(15, "");//V_QTY
			cs.setString(16, "");//V_PARAM1
			cs.setString(17, "");//V_PARAM2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(19);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("ITEM_GROUP_TYPE", rs.getString("ITEM_GROUP_TYPE"));
				subObject.put("ITEM_GROUP_TYPE_NM", rs.getString("ITEM_GROUP_TYPE_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
	
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
				
		} else if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_ITEM_NM			
			cs.setString(6, "");//V_A_AMT			
			cs.setString(7, "");//V_B_AMT			
			cs.setString(8, "");//V_C_AMT			
			cs.setString(9, "");//V_D_AMT
			cs.setString(10, "");//V_E_AMT
			cs.setString(11, "");//V_F_AMT
			cs.setString(12, "");//V_G_AMT
			cs.setString(13, "");//V_H_AMT
			cs.setString(14, "");//V_J_AMT
			cs.setString(15, "");//V_QTY
			cs.setString(16, "");//V_PARAM1
			cs.setString(17, "");//V_PARAM2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("CUR")) {
			cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_ITEM_NM			
			cs.setString(6, "");//V_A_AMT			
			cs.setString(7, "");//V_B_AMT			
			cs.setString(8, "");//V_C_AMT			
			cs.setString(9, "");//V_D_AMT
			cs.setString(10, "");//V_E_AMT
			cs.setString(11, "");//V_F_AMT
			cs.setString(12, "");//V_G_AMT
			cs.setString(13, "");//V_H_AMT
			cs.setString(14, "");//V_J_AMT
			cs.setString(15, "");//V_QTY
			cs.setString(16, "");//V_PARAM1
			cs.setString(17, "");//V_PARAM2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(19);
			if (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PRE_STK_AMT", rs.getString("PRE_STK_AMT"));
				subObject.put("TG_STK_AMT", rs.getString("TG_STK_AMT"));
				subObject.put("CUR_STK_AMT", rs.getString("CUR_STK_AMT"));
				subObject.put("STK_RATE", rs.getString("STK_RATE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.contains("PIE")) {
			cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_ITEM_NM			
			cs.setString(6, "");//V_A_AMT			
			cs.setString(7, "");//V_B_AMT			
			cs.setString(8, "");//V_C_AMT			
			cs.setString(9, "");//V_D_AMT
			cs.setString(10, "");//V_E_AMT
			cs.setString(11, "");//V_F_AMT
			cs.setString(12, "");//V_G_AMT
			cs.setString(13, "");//V_H_AMT
			cs.setString(14, "");//V_J_AMT
			cs.setString(15, "");//V_QTY
			cs.setString(16, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
			cs.setString(17, "");//V_PARAM2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(19);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("AMT", rs.getString("AMT"));
				subObject.put("DIV", rs.getString("DIV"));
				subObject.put("RATE", rs.getString("RATE"));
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
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();

					cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(5, V_ITEM_NM);//V_ITEM_NM			
					cs.setString(6, "");//V_A_AMT			
					cs.setString(7, "");//V_B_AMT			
					cs.setString(8, "");//V_C_AMT			
					cs.setString(9, "");//V_D_AMT
					cs.setString(10, "");//V_E_AMT
					cs.setString(11, "");//V_F_AMT
					cs.setString(12, "");//V_G_AMT
					cs.setString(13, "");//V_H_AMT
					cs.setString(14, "");//V_J_AMT
					cs.setString(15, V_QTY);//V_QTY
					cs.setString(16, "");//V_PARAM1
					cs.setString(17, "");//V_PARAM2
					cs.setString(18, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();

				cs = conn.prepareCall("call USP_003_S_PRE_ITEM_STK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(5, V_ITEM_NM);//V_ITEM_NM			
				cs.setString(6, "");//V_A_AMT			
				cs.setString(7, "");//V_B_AMT			
				cs.setString(8, "");//V_C_AMT			
				cs.setString(9, "");//V_D_AMT
				cs.setString(10, "");//V_E_AMT
				cs.setString(11, "");//V_F_AMT
				cs.setString(12, "");//V_G_AMT
				cs.setString(13, "");//V_H_AMT
				cs.setString(14, "");//V_J_AMT
				cs.setString(15, V_QTY);//V_QTY
				cs.setString(16, "");//V_PARAM1
				cs.setString(17, "");//V_PARAM2
				cs.setString(18, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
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


