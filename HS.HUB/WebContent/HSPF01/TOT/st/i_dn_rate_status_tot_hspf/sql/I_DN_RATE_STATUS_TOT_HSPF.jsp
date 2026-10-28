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
		String V_BS_DT = request.getParameter("V_BS_DT") == null ? "" : request.getParameter("V_BS_DT").toUpperCase().substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_CGP_NM = request.getParameter("V_CGP_NM") == null ? "" : request.getParameter("V_CGP_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("INIT")) {
			String result = "";
			
			cs = conn.prepareCall("call USP_003_I_DN_RATE_STATUS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_BS_DT
			cs.setString(4, "");//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "");//V_CGP_NM
			cs.setString(7, "");//V_REMARK
			cs.setString(8, "");//V_MEASURES
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			if (rs.next()) {
				subObject = new JSONObject();
				subObject.put("RATIO", rs.getString("RATIO"));
				subObject.put("M0", rs.getString("M0"));
				subObject.put("M1", rs.getString("M1"));
				subObject.put("M2", rs.getString("M2"));
				subObject.put("M3", rs.getString("M3"));
				subObject.put("M4", rs.getString("M4"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("C")) {
			cs = conn.prepareCall("call USP_003_I_DN_RATE_STATUS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_BS_DT
			cs.setString(4, "");//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "");//V_CGP_NM
			cs.setString(7, "");//V_REMARK
			cs.setString(8, "");//V_MEASURES
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_I_DN_RATE_STATUS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_BS_DT
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM 
			cs.setString(6, V_CGP_NM);//V_CGP_NM
			cs.setString(7, "");//V_REMARK
			cs.setString(8, "");//V_MEASURES
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("FR_M_QTY", rs.getString("FR_M_QTY"));
				subObject.put("FR_D_QTY", rs.getString("FR_D_QTY"));
				subObject.put("FR_AVL_QTY", rs.getString("FR_AVL_QTY"));
				subObject.put("FR_PREV1_QTY", rs.getString("FR_PREV1_QTY"));
				subObject.put("FR_PREV2_QTY", rs.getString("FR_PREV2_QTY"));
				subObject.put("FR_PREV3_QTY", rs.getString("FR_PREV3_QTY"));
				subObject.put("FR_PREV1_USE_RT", rs.getString("FR_PREV1_USE_RT"));
				subObject.put("FR_PREV2_USE_RT", rs.getString("FR_PREV2_USE_RT"));
				subObject.put("FR_PREV3_USE_RT", rs.getString("FR_PREV3_USE_RT"));
				subObject.put("AVL_TOT_USE_QTY", rs.getString("AVL_TOT_USE_QTY"));
				subObject.put("AVL_TOT_USE_RT", rs.getString("AVL_TOT_USE_RT"));
				subObject.put("AVL_DAY_USE_RT", rs.getString("AVL_DAY_USE_RT"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("MEASURES", rs.getString("MEASURES"));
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
					V_BS_DT = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					String V_MEASURES = hashMap.get("MEASURES") == null ? "" : hashMap.get("MEASURES").toString();

					cs = conn.prepareCall("call USP_003_I_DN_RATE_STATUS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BS_DT);//V_BS_DT
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
					cs.setString(5, "");//V_ITEM_NM 
					cs.setString(6, "");//V_CGP_NM
					cs.setString(7, V_REMARK);//V_REMARK
					cs.setString(8, V_MEASURES);//V_MEASURES
					cs.setString(9, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BS_DT = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				String V_MEASURES = jsondata.get("MEASURES") == null ? "" : jsondata.get("MEASURES").toString();

				cs = conn.prepareCall("call USP_003_I_DN_RATE_STATUS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BS_DT);//V_BS_DT
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
				cs.setString(5, "");//V_ITEM_NM 
				cs.setString(6, "");//V_CGP_NM
				cs.setString(7, V_REMARK);//V_REMARK
				cs.setString(8, V_MEASURES);//V_MEASURES
				cs.setString(9, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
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


