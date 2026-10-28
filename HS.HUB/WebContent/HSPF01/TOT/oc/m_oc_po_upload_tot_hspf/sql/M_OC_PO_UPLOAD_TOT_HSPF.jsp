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
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_UPLOAD_NO = request.getParameter("V_UPLOAD_NO") == null ? "" : request.getParameter("V_UPLOAD_NO").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "HSN");//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_UPLOAD_NO);//V_UPLOAD_NO
			cs.setString(4, V_S_BP_CD);//V_S_BP_CD
			cs.setString(5, "");//V_PO_PRC
			cs.setString(6, "");//V_PO_QTY1
			cs.setString(7, "");//V_PO_QTY2
			cs.setString(8, "");//V_PO_QTY3
			cs.setString(9, "");//V_PO_QTY4
			cs.setString(10, "");//V_M_BP_CD
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_UPLOAD_SEQ
			cs.setString(13, "");//V_BP_ITEM_CD
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("PO_PRC", rs.getString("PO_PRC"));
				subObject.put("PO_QTY1", rs.getString("PO_QTY1"));
				subObject.put("PO_QTY2", rs.getString("PO_QTY2"));
				subObject.put("PO_QTY3", rs.getString("PO_QTY3"));
				subObject.put("PO_QTY4", rs.getString("PO_QTY4"));
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("UPLOAD_NO", rs.getString("UPLOAD_NO"));
				subObject.put("UPLOAD_SEQ", rs.getString("UPLOAD_SEQ"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("ITEM")) {
			cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "HSN");//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_UPLOAD_NO
			cs.setString(4, V_S_BP_CD);//V_BP_CD
			cs.setString(5, "");//V_PO_PRC
			cs.setString(6, "");//V_PO_QTY1
			cs.setString(7, "");//V_PO_QTY2
			cs.setString(8, "");//V_PO_QTY3
			cs.setString(9, "");//V_PO_QTY4
			cs.setString(10, "");//V_M_BP_CD
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_UPLOAD_SEQ
			cs.setString(13, "");//V_BP_ITEM_CD
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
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
			V_UPLOAD_NO = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String V_UPLOAD_SEQ = hashMap.get("UPLOAD_SEQ") == null ? "" : hashMap.get("UPLOAD_SEQ").toString();
					String V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_BP_ITEM_CD = hashMap.get("BP_ITEM_CD") == null ? "" : hashMap.get("BP_ITEM_CD").toString();
					String V_PO_PRC = hashMap.get("PO_PRC") == null ? "" : hashMap.get("PO_PRC").toString();
					String V_PO_QTY1 = hashMap.get("PO_QTY1") == null ? "" : hashMap.get("PO_QTY1").toString();
					String V_PO_QTY2 = hashMap.get("PO_QTY2") == null ? "" : hashMap.get("PO_QTY2").toString();
					String V_PO_QTY3 = hashMap.get("PO_QTY3") == null ? "" : hashMap.get("PO_QTY3").toString();
					String V_PO_QTY4 = hashMap.get("PO_QTY4") == null ? "" : hashMap.get("PO_QTY4").toString();
					
					if(!V_TYPE.equals("I")){
						V_UPLOAD_NO = hashMap.get("UPLOAD_NO") == null ? "" : hashMap.get("UPLOAD_NO").toString();
					}
					
					if(V_TYPE.equals("I") && i==0){
						cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "HSN");//V_COMP_ID 		
						cs.setString(2, "H");//V_TYPE
						cs.setString(3, "");//V_UPLOAD_NO
						cs.setString(4, V_S_BP_CD);//V_BP_CD
						cs.setString(5, "");//V_PO_PRC
						cs.setString(6, "");//V_PO_QTY1
						cs.setString(7, "");//V_PO_QTY2
						cs.setString(8, "");//V_PO_QTY3
						cs.setString(9, "");//V_PO_QTY4
						cs.setString(10, "");//V_M_BP_CD
						cs.setString(11, "");//V_ITEM_CD
						cs.setString(12, "");//V_UPLOAD_SEQ
						cs.setString(13, "");//V_BP_ITEM_CD
						cs.setString(14, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(15);
						if (rs.next()) {
							V_UPLOAD_NO = rs.getString("res");
						}
					}

					cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "HSN");//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_UPLOAD_NO);//V_UPLOAD_NO
					cs.setString(4, V_S_BP_CD);//V_BP_CD
					cs.setString(5, V_PO_PRC);//V_PO_PRC
					cs.setString(6, V_PO_QTY1);//V_PO_QTY1
					cs.setString(7, V_PO_QTY2);//V_PO_QTY2
					cs.setString(8, V_PO_QTY3);//V_PO_QTY3
					cs.setString(9, V_PO_QTY4);//V_PO_QTY4
					cs.setString(10, V_M_BP_CD);//V_M_BP_CD
					cs.setString(11, V_ITEM_CD);//V_ITEM_CD
					cs.setString(12, V_UPLOAD_SEQ);//V_UPLOAD_SEQ
					cs.setString(13, V_BP_ITEM_CD);//V_BP_ITEM_CD
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_UPLOAD_SEQ = jsondata.get("UPLOAD_SEQ") == null ? "" : jsondata.get("UPLOAD_SEQ").toString();
				String V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_BP_ITEM_CD = jsondata.get("BP_ITEM_CD") == null ? "" : jsondata.get("BP_ITEM_CD").toString();
				String V_PO_PRC = jsondata.get("PO_PRC") == null ? "" : jsondata.get("PO_PRC").toString();
				String V_PO_QTY1 = jsondata.get("PO_QTY1") == null ? "" : jsondata.get("PO_QTY1").toString();
				String V_PO_QTY2 = jsondata.get("PO_QTY2") == null ? "" : jsondata.get("PO_QTY2").toString();
				String V_PO_QTY3 = jsondata.get("PO_QTY3") == null ? "" : jsondata.get("PO_QTY3").toString();
				String V_PO_QTY4 = jsondata.get("PO_QTY4") == null ? "" : jsondata.get("PO_QTY4").toString();
				
				if(!V_TYPE.equals("I")){
					V_UPLOAD_NO = jsondata.get("UPLOAD_NO") == null ? "" : jsondata.get("UPLOAD_NO").toString();
				}
				
				if(V_TYPE.equals("I")){
					cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "HSN");//V_COMP_ID 		
					cs.setString(2, "H");//V_TYPE
					cs.setString(3, "");//V_UPLOAD_NO
					cs.setString(4, V_S_BP_CD);//V_BP_CD
					cs.setString(5, "");//V_PO_PRC
					cs.setString(6, "");//V_PO_QTY1
					cs.setString(7, "");//V_PO_QTY2
					cs.setString(8, "");//V_PO_QTY3
					cs.setString(9, "");//V_PO_QTY4
					cs.setString(10, "");//V_M_BP_CD
					cs.setString(11, "");//V_ITEM_CD
					cs.setString(12, "");//V_UPLOAD_SEQ
					cs.setString(13, "");//V_BP_ITEM_CD
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(15);
					if (rs.next()) {
						V_UPLOAD_NO = rs.getString("res");
					}
				}

				cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, "HSN");//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_UPLOAD_NO);//V_UPLOAD_NO
				cs.setString(4, V_S_BP_CD);//V_BP_CD
				cs.setString(5, V_PO_PRC);//V_PO_PRC
				cs.setString(6, V_PO_QTY1);//V_PO_QTY1
				cs.setString(7, V_PO_QTY2);//V_PO_QTY2
				cs.setString(8, V_PO_QTY3);//V_PO_QTY3
				cs.setString(9, V_PO_QTY4);//V_PO_QTY4
				cs.setString(10, V_M_BP_CD);//V_M_BP_CD
				cs.setString(11, V_ITEM_CD);//V_ITEM_CD
				cs.setString(12, V_UPLOAD_SEQ);//V_UPLOAD_SEQ
				cs.setString(13, V_BP_ITEM_CD);//V_BP_ITEM_CD
				cs.setString(14, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_UPLOAD_NO);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CFM")) {
			cs = conn.prepareCall("call USP_003_M_OC_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "HSN");//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_UPLOAD_NO);//V_UPLOAD_NO
			cs.setString(4, V_S_BP_CD);//V_BP_CD
			cs.setString(5, "");//V_PO_PRC
			cs.setString(6, "");//V_PO_QTY1
			cs.setString(7, "");//V_PO_QTY2
			cs.setString(8, "");//V_PO_QTY3
			cs.setString(9, "");//V_PO_QTY4
			cs.setString(10, "");//V_M_BP_CD
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_UPLOAD_SEQ
			cs.setString(13, V_YYYYMM);//V_BP_ITEM_CD
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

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
