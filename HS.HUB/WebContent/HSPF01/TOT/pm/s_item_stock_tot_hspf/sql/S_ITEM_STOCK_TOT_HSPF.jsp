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

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_S_ITEM_STOCK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_BS_MNTH
			cs.setString(4, "");//V_ITEM_CD
			cs.setString(5, "");//V_ITEM_NM
			cs.setString(6, "");//V_PO_USR_NM
			cs.setString(7, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, "");//V_PO_TYPE
			cs.setString(10, "");//V_PO_USR_ID
			cs.setString(11, "");//V_OTHR
			cs.setString(12, "");//V_DECREASE_REASON
			cs.setString(13, "");//V_INCREASE_REASON
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
				subObject.put("ITEM_TYPE_NM", rs.getString("ITEM_TYPE_NM"));
				subObject.put("BF_AMT", rs.getString("BF_AMT"));
				subObject.put("BS_AMT", rs.getString("BS_AMT"));
				subObject.put("DIFF_AMT", rs.getString("DIFF_AMT"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("IV_TYPE_NM", rs.getString("IV_TYPE_NM"));
// 				subObject.put("PO_USR_ID", rs.getString("PO_USR_ID"));
// 				subObject.put("OTHR", rs.getString("OTHR"));
				subObject.put("DECREASE_REASON", rs.getString("DECREASE_REASON"));
				subObject.put("INCREASE_REASON", rs.getString("INCREASE_REASON"));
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
				cs = conn.prepareCall("call USP_003_S_ITEM_STOCK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_BS_MNTH
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD
				cs.setString(5, V_ITEM_NM);//V_ITEM_NM
				cs.setString(6, "");//V_PO_USR_NM
				cs.setString(7, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(9, "");//V_PO_TYPE
				cs.setString(10, "");//V_PO_USR_ID
				cs.setString(11, "");//V_OTHR
				cs.setString(12, "");//V_DECREASE_REASON
				cs.setString(13, "");//V_INCREASE_REASON
				cs.executeQuery();
				
				rs = (ResultSet) cs.getObject(8);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
					subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
					subObject.put("PO_USR_NM", rs.getString("PO_USR_NM"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
					subObject.put("BF_QTY", rs.getString("BF_QTY"));
					subObject.put("BF_AMT", rs.getString("BF_AMT"));
					subObject.put("BS_QTY", rs.getString("BS_QTY"));
					subObject.put("BS_AMT", rs.getString("BS_AMT"));
					subObject.put("DIFF_QTY", rs.getString("DIFF_QTY"));
					subObject.put("DIFF_AMT", rs.getString("DIFF_AMT"));
					subObject.put("REMARK", rs.getString("REMARK"));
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
					String V_ITEM_TYPE = hashMap.get("ITEM_TYPE") == null ? "" : hashMap.get("ITEM_TYPE").toString();
					String V_IV_TYPE = hashMap.get("IV_TYPE") == null ? "" : hashMap.get("IV_TYPE").toString();
// 					String V_OTHR = hashMap.get("OTHR") == null ? "" : hashMap.get("OTHR").toString();
					String V_DECREASE_REASON = hashMap.get("DECREASE_REASON") == null ? "" : hashMap.get("DECREASE_REASON").toString();
					String V_INCREASE_REASON = hashMap.get("INCREASE_REASON") == null ? "" : hashMap.get("INCREASE_REASON").toString();

					cs = conn.prepareCall("call USP_003_S_ITEM_STOCK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_BS_MNTH
					cs.setString(4, "");//V_ITEM_CD
					cs.setString(5, "");//V_ITEM_NM
					cs.setString(6, "");//V_PO_USR_NM
					cs.setString(7, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(9, V_ITEM_TYPE);//V_ITEM_TYPE
					cs.setString(10, V_IV_TYPE);//V_IV_TYPE
					cs.setString(11, "");//V_TMP
					cs.setString(12, V_DECREASE_REASON);//V_DECREASE_REASON
					cs.setString(13, V_INCREASE_REASON);//V_INCREASE_REASON
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				String V_ITEM_TYPE = jsondata.get("ITEM_TYPE") == null ? "" : jsondata.get("ITEM_TYPE").toString();
				String V_IV_TYPE = jsondata.get("IV_TYPE") == null ? "" : jsondata.get("IV_TYPE").toString();
// 				String V_OTHR = jsondata.get("OTHR") == null ? "" : jsondata.get("OTHR").toString();
				String V_DECREASE_REASON = jsondata.get("DECREASE_REASON") == null ? "" : jsondata.get("DECREASE_REASON").toString();
				String V_INCREASE_REASON = jsondata.get("INCREASE_REASON") == null ? "" : jsondata.get("INCREASE_REASON").toString();

				cs = conn.prepareCall("call USP_003_S_ITEM_STOCK_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_BS_MNTH
				cs.setString(4, "");//V_ITEM_CD
				cs.setString(5, "");//V_ITEM_NM
				cs.setString(6, "");//V_PO_USR_NM
				cs.setString(7, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(9, V_ITEM_TYPE);//V_ITEM_TYPE
				cs.setString(10, V_IV_TYPE);//V_IV_TYPE
				cs.setString(11, "");//V_TMP
				cs.setString(12, V_DECREASE_REASON);//V_DECREASE_REASON
				cs.setString(13, V_INCREASE_REASON);//V_INCREASE_REASON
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


