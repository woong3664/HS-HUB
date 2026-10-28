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
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String W_M_BP_CD2 = request.getParameter("W_M_BP_CD2") == null ? "" : request.getParameter("W_M_BP_CD2");
		String W_M_BP_NM2 = request.getParameter("W_M_BP_NM2") == null ? "" : request.getParameter("W_M_BP_NM2");


		if (V_TYPE.equals("W_BP_S")) {
			cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "W_BP_S");//V_TYPE
			cs.setString(2, "");//V_COMP_ID 		
			cs.setString(3, "");//V_USR_ID 		
			cs.setString(4, "");//V_M_BP_CD 
			cs.setString(5, "");//V_S_BP_CD
			cs.setString(6, "");//V_FR_DT          
			cs.setString(7, "");//V_TO_DT          
			cs.setString(8, "");//V_MVMT_NO        
			cs.setString(9, "");//V_DC_NO                 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_ITEM_MN
			cs.executeQuery();
			
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("W_BP_CD", rs.getString("W_BP_CD"));
				subObject.put("W_BP_NM", rs.getString("W_BP_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		}   else if (V_TYPE.equals("W_BP_U")){
			cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "W_BP_U");//V_TYPE
			cs.setString(2, "");//V_COMP_ID 		
			cs.setString(3, V_USR_ID);//V_USR_ID 		
			cs.setString(4, W_M_BP_CD2);//V_M_BP_CD 
			cs.setString(5, "");//V_S_BP_CD
			cs.setString(6, "");//V_FR_DT          
			cs.setString(7, "");//V_TO_DT          
			cs.setString(8, "");//V_MVMT_NO        
			cs.setString(9, "");//V_DC_NO                 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, W_M_BP_NM2);//V_ITEM_MN
			cs.execute();
			
		}  else if (V_TYPE.equals("SYNC")) {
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
					//V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String W_V_TYPE = hashMap.get("W_V_TYPE3") == null ? "" : hashMap.get("W_V_TYPE3").toString();
					W_M_BP_CD2 = hashMap.get("W_M_BP_CD2") == null ? "" : hashMap.get("W_M_BP_CD2").toString();
					W_M_BP_NM2 = hashMap.get("W_M_BP_NM2") == null ? "" : hashMap.get("W_M_BP_NM2").toString();
					String W_BP_CD = hashMap.get("W_BP_CD") == null ? "" : hashMap.get("W_BP_CD").toString();
					
					if(W_V_TYPE.equals("W_BP_D")){
						cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "W_BP_D");//V_TYPE
						cs.setString(2, "");//V_COMP_ID 		
						cs.setString(3, V_USR_ID);//V_USR_ID 		
						cs.setString(4, W_BP_CD);//V_M_BP_CD 
						cs.setString(5, "");//V_S_BP_CD
						cs.setString(6, "");//V_FR_DT          
						cs.setString(7, "");//V_TO_DT          
						cs.setString(8, "");//V_MVMT_NO        
						cs.setString(9, "");//V_DC_NO                 
						cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(11, "");//V_ITEM_CD
						cs.setString(12, "");//V_ITEM_MN
						cs.execute();
					}
				
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				String W_V_TYPE = jsondata.get("W_V_TYPE3") == null ? "" : jsondata.get("W_V_TYPE3").toString();
				W_M_BP_CD2 = jsondata.get("W_M_BP_CD2") == null ? "" : jsondata.get("W_M_BP_CD2").toString();
				W_M_BP_NM2 = jsondata.get("W_M_BP_NM2") == null ? "" : jsondata.get("W_M_BP_NM2").toString();				
				String W_S_ITEM_CD2 = jsondata.get("W_S_ITEM_CD2") == null ? "" : jsondata.get("W_S_ITEM_CD2").toString();
				String W_BP_CD = jsondata.get("W_BP_CD") == null ? "" : jsondata.get("W_BP_CD").toString();
				
				
				if(W_V_TYPE.equals("W_BP_D")){
					cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "W_BP_D");//V_TYPE
					cs.setString(2, "");//V_COMP_ID 		
					cs.setString(3, V_USR_ID);//V_USR_ID 		
					cs.setString(4, W_BP_CD);//V_M_BP_CD 
					cs.setString(5, "");//V_S_BP_CD
					cs.setString(6, "");//V_FR_DT          
					cs.setString(7, "");//V_TO_DT          
					cs.setString(8, "");//V_MVMT_NO        
					cs.setString(9, "");//V_DC_NO                 
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(11, "");//V_ITEM_CD
					cs.setString(12, "");//V_ITEM_MN
					cs.execute();
					
				}
				
	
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


