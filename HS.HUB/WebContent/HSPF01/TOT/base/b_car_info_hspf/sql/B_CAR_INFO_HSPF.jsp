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
		String V_GRID = request.getParameter("GRID") == null ? "" : request.getParameter("GRID");
		String V_CAR_TYPE = request.getParameter("V_CAR_TYPE") == null ? "" : request.getParameter("V_CAR_TYPE").toUpperCase();
		String V_CAR_NO = request.getParameter("V_CAR_NO") == null ? "" : request.getParameter("V_CAR_NO").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		if(V_CAR_TYPE.equals("전체")) {
			V_CAR_TYPE = "";
		}
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_B_CAR_INFO_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_CAR_TYPE);//V_CAR_TYPE			
			cs.setString(4, V_CAR_NO);//V_CAR_NO			
			cs.setString(5, "");//V_CAR_BP_CD			
			cs.setString(6, "");//V_CAR_USR_NM			
			cs.setString(7, "");//V_CAR_USR_TEL			
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CAR_NO", rs.getString("CAR_NO"));
				subObject.put("CAR_TYPE", rs.getString("CAR_TYPE"));
				subObject.put("CAR_BP_CD", rs.getString("CAR_BP_CD"));
				subObject.put("CAR_USR_NM", rs.getString("CAR_USR_NM"));
				subObject.put("CAR_USR_TEL", rs.getString("CAR_USR_TEL"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CAR")) {
			cs = conn.prepareCall("call USP_B_CAR_INFO_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_CAR_TYPE);//V_CAR_TYPE			
			cs.setString(4, V_CAR_NO);//V_CAR_NO			
			cs.setString(5, "");//V_CAR_BP_CD			
			cs.setString(6, "");//V_CAR_USR_NM			
			cs.setString(7, "");//V_CAR_USR_TEL			
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			
			if(V_GRID.equals("N")) {
				subObject = new JSONObject();
				subObject.put("CAR_TYPE", "전체");
				jsonArray.add(subObject);
			}
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CAR_TYPE", rs.getString("CAR_TYPE"));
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
					V_CAR_TYPE = hashMap.get("CAR_TYPE") == null ? "" : hashMap.get("CAR_TYPE").toString();
					V_CAR_NO = hashMap.get("CAR_NO") == null ? "" : hashMap.get("CAR_NO").toString().toUpperCase();
					String V_CAR_BP_CD = hashMap.get("CAR_BP_CD") == null ? "" : hashMap.get("CAR_BP_CD").toString();
					String V_CAR_USR_NM = hashMap.get("CAR_USR_NM") == null ? "" : hashMap.get("CAR_USR_NM").toString();
					String V_CAR_USR_TEL = hashMap.get("CAR_USR_TEL") == null ? "" : hashMap.get("CAR_USR_TEL").toString();

					cs = conn.prepareCall("call USP_B_CAR_INFO_HSPF(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_CAR_TYPE);//V_CAR_TYPE			
					cs.setString(4, V_CAR_NO);//V_CAR_NO			
					cs.setString(5, V_CAR_BP_CD);//V_CAR_BP_CD			
					cs.setString(6, V_CAR_USR_NM);//V_CAR_USR_NM			
					cs.setString(7, V_CAR_USR_TEL);//V_CAR_USR_TEL			
					cs.setString(8, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_CAR_TYPE = jsondata.get("CAR_TYPE") == null ? "" : jsondata.get("CAR_TYPE").toString();
				V_CAR_NO = jsondata.get("CAR_NO") == null ? "" : jsondata.get("CAR_NO").toString().toUpperCase();
				String V_CAR_BP_CD = jsondata.get("CAR_BP_CD") == null ? "" : jsondata.get("CAR_BP_CD").toString();
				String V_CAR_USR_NM = jsondata.get("CAR_USR_NM") == null ? "" : jsondata.get("CAR_USR_NM").toString();
				String V_CAR_USR_TEL = jsondata.get("CAR_USR_TEL") == null ? "" : jsondata.get("CAR_USR_TEL").toString();

				cs = conn.prepareCall("call USP_B_CAR_INFO_HSPF(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CAR_TYPE);//V_CAR_TYPE			
				cs.setString(4, V_CAR_NO);//V_CAR_NO			
				cs.setString(5, V_CAR_BP_CD);//V_CAR_BP_CD			
				cs.setString(6, V_CAR_USR_NM);//V_CAR_USR_NM			
				cs.setString(7, V_CAR_USR_TEL);//V_CAR_USR_TEL			
				cs.setString(8, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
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


