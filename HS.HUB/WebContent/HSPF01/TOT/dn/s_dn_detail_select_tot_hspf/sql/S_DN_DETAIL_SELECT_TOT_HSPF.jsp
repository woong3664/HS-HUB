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
		String V_DN_DT = request.getParameter("V_DN_DT") == null ? "" : request.getParameter("V_DN_DT").substring(0, 10);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_S_DN_DETAIL_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT);//V_DN_DT
			cs.setString(4, "");//V_BP_CD
			cs.setString(5, "");//V_DD_NO
			cs.setString(6, "");//V_TMP1
			cs.setString(7, "");//V_TMP2
			cs.setString(8, "");//V_TMP3
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("GUBUN1", rs.getString("GUBUN1"));
				subObject.put("GUBUN2", rs.getString("GUBUN2"));
				subObject.put("GUBUN3", rs.getString("GUBUN3"));
				subObject.put("REQ_D_QTY", rs.getString("REQ_D_QTY"));
				subObject.put("DN_D_QTY", rs.getString("DN_D_QTY"));
				subObject.put("D_RT", rs.getString("D_RT"));
				subObject.put("REQ_M_QTY", rs.getString("REQ_M_QTY"));
				subObject.put("DN_M_QTY", rs.getString("DN_M_QTY"));
				subObject.put("M_RT", rs.getString("M_RT"));
				subObject.put("REQ_Y_QTY", rs.getString("REQ_Y_QTY"));
				subObject.put("DN_Y_QTY", rs.getString("DN_Y_QTY"));
				subObject.put("Y_RT", rs.getString("Y_RT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		
		} else if (V_TYPE.equals("S2")) {
			cs = conn.prepareCall("call USP_003_S_DN_DETAIL_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT);//V_DN_DT
			cs.setString(4, "");//V_BP_CD
			cs.setString(5, "");//V_DD_NO
			cs.setString(6, "");//V_TMP1
			cs.setString(7, "");//V_TMP2
			cs.setString(8, "");//V_TMP3
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("SL_NM", rs.getString("SL_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("REQ_D_QTY", rs.getString("REQ_D_QTY"));
				subObject.put("DN_D_QTY", rs.getString("DN_D_QTY"));
				subObject.put("D_RT", rs.getString("D_RT"));
				subObject.put("REQ_M_QTY", rs.getString("REQ_M_QTY"));
				subObject.put("DN_M_QTY", rs.getString("DN_M_QTY"));
				subObject.put("M_RT", rs.getString("M_RT"));
				subObject.put("REQ_Y_QTY", rs.getString("REQ_Y_QTY"));
				subObject.put("DN_Y_QTY", rs.getString("DN_Y_QTY"));
				subObject.put("Y_RT", rs.getString("Y_RT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("S3H")) {
			cs = conn.prepareCall("call USP_003_S_DN_DETAIL_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT);//V_DN_DT
			cs.setString(4, V_BP_CD);//V_BP_CD
			cs.setString(5, "");//V_DD_NO
			cs.setString(6, "");//V_TMP1
			cs.setString(7, "");//V_TMP2
			cs.setString(8, "");//V_TMP3
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DD_NO", rs.getString("DD_NO"));
				subObject.put("TIME1", rs.getString("TIME1"));
				subObject.put("TIME2", rs.getString("TIME2"));
				subObject.put("TIME3", rs.getString("TIME3"));
				subObject.put("TIME4", rs.getString("TIME4"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("S3")) {
			cs = conn.prepareCall("call USP_003_S_DN_DETAIL_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT);//V_DN_DT
			cs.setString(4, V_BP_CD);//V_BP_CD
			cs.setString(5, "");//V_DD_NO
			cs.setString(6, "");//V_TMP1
			cs.setString(7, "");//V_TMP2
			cs.setString(8, "");//V_TMP3
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("STATUS", rs.getString("STATUS"));
				subObject.put("DN_NO", rs.getString("DN_NO"));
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
					String V_DD_NO = hashMap.get("DD_NO") == null ? "" : hashMap.get("DD_NO").toString();

					cs = conn.prepareCall("call USP_003_S_DN_DETAIL_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_DN_DT
					cs.setString(4, "");//V_BP_CD
					cs.setString(5, V_DD_NO);//V_DD_NO
					cs.setString(6, "");//V_TMP1
					cs.setString(7, "");//V_TMP2
					cs.setString(8, "");//V_TMP3
					cs.setString(9, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_DD_NO = jsondata.get("DD_NO") == null ? "" : jsondata.get("DD_NO").toString();

				cs = conn.prepareCall("call USP_003_S_DN_DETAIL_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_DN_DT
				cs.setString(4, "");//V_BP_CD
				cs.setString(5, V_DD_NO);//V_DD_NO
				cs.setString(6, "");//V_TMP1
				cs.setString(7, "");//V_TMP2
				cs.setString(8, "");//V_TMP3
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


