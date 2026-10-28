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
<%@ page import="java.util.*"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_YYYY = request.getParameter("V_YYYY") == null ? "" : request.getParameter("V_YYYY").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		if (V_TYPE.equals("S")) {
			
			cs = conn.prepareCall("call USP_003_S_CUST_LIMIT_REG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BP_CD);//V_BP_CD
			cs.setString(4, V_BP_NM);//V_BP_NM
			cs.setString(5, V_YYYY);//V_YYYY
			cs.setString(6, "");//V_LIMIT_AMT
			cs.setString(7, "");//V_BP_SEQ
			cs.setString(8, "");//V_ITEM_GROUP_TYPE
			cs.setString(9, "");//V_PARAM1
			cs.setString(10, "");//V_PARAM2
			cs.setString(11, "");//V_PARAM3
			cs.setString(12, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("LIMIT_AMT", rs.getString("LIMIT_AMT"));
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("BP_SEQ", rs.getString("BP_SEQ"));
				subObject.put("LIMIT_DT", rs.getString("LIMIT_DT"));
				subObject.put("CUR_BILL_AMT", rs.getString("CUR_BILL_AMT"));
				subObject.put("BILL_RATE", rs.getString("BILL_RATE"));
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

		} else if (V_TYPE.equals("SD")) {
			
			String V_BP_SEQ = request.getParameter("V_BP_SEQ") == null ? "" : request.getParameter("V_BP_SEQ").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_S_CUST_LIMIT_REG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BP_CD);//V_BP_CD
			cs.setString(4, "");//V_BP_NM
			cs.setString(5, V_YYYY);//V_YYYY
			cs.setString(6, "");//V_LIMIT_AMT
			cs.setString(7, V_BP_SEQ);//V_BP_SEQ
			cs.setString(8, "");//V_ITEM_GROUP_TYPE
			cs.setString(9, "");//V_PARAM1
			cs.setString(10, "");//V_PARAM2
			cs.setString(11, "");//V_PARAM3
			cs.setString(12, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_SEQ", rs.getString("BP_SEQ"));
				subObject.put("ITEM_GROUP_TYPE", rs.getString("ITEM_GROUP_TYPE"));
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
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_YYYY = hashMap.get("YYYY") == null ? "" : hashMap.get("YYYY").toString();
					String V_LIMIT_AMT = hashMap.get("LIMIT_AMT") == null ? "" : hashMap.get("LIMIT_AMT").toString();
					String V_BP_SEQ = hashMap.get("BP_SEQ") == null ? "" : hashMap.get("BP_SEQ").toString();
					String V_ITEM_GROUP_TYPE = hashMap.get("ITEM_GROUP_TYPE") == null ? "" : hashMap.get("ITEM_GROUP_TYPE").toString();
					String V_LIMIT_DT = hashMap.get("LIMIT_DT") == null ? "" : hashMap.get("LIMIT_DT").toString(); 
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString(); 

					cs = conn.prepareCall("call USP_003_S_CUST_LIMIT_REG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD
					cs.setString(4, "");//V_BP_NM
					cs.setString(5, V_YYYY);//V_YYYY
					cs.setString(6, V_LIMIT_AMT);//V_LIMIT_AMT
					cs.setString(7, V_BP_SEQ);//V_BP_SEQ
					cs.setString(8, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
					cs.setString(9, V_LIMIT_DT);//V_PARAM1
					cs.setString(10, V_REMARK);//V_PARAM2
					cs.setString(11, "");//V_PARAM3
					cs.setString(12, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_YYYY = jsondata.get("YYYY") == null ? "" : jsondata.get("YYYY").toString();
				String V_LIMIT_AMT = jsondata.get("LIMIT_AMT") == null ? "" : jsondata.get("LIMIT_AMT").toString();
				String V_BP_SEQ = jsondata.get("BP_SEQ") == null ? "" : jsondata.get("BP_SEQ").toString();
				String V_ITEM_GROUP_TYPE = jsondata.get("ITEM_GROUP_TYPE") == null ? "" : jsondata.get("ITEM_GROUP_TYPE").toString();
				String V_LIMIT_DT = jsondata.get("LIMIT_DT") == null ? "" : jsondata.get("LIMIT_DT").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				cs = conn.prepareCall("call USP_003_S_CUST_LIMIT_REG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BP_CD);//V_BP_CD
				cs.setString(4, "");//V_BP_NM
				cs.setString(5, V_YYYY);//V_YYYY
				cs.setString(6, V_LIMIT_AMT);//V_LIMIT_AMT
				cs.setString(7, V_BP_SEQ);//V_BP_SEQ
				cs.setString(8, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
				cs.setString(9, V_LIMIT_DT);//V_PARAM1
				cs.setString(10, V_REMARK);//V_PARAM2
				cs.setString(11, "");//V_PARAM3
				cs.setString(12, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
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


