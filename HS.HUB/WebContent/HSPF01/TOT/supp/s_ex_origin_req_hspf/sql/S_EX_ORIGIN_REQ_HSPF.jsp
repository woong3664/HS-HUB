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
<%@ page import="java.net.*"%>
<%@ page import="java.io.*"%>
<%@ page import="java.lang.reflect.InvocationTargetException"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.Map"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	String V_PO_NO = "";
	String V_PO_SEQ = "";

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_BP_ALIAS = request.getParameter("V_BP_ALIAS") == null ? "" : request.getParameter("V_BP_ALIAS").toUpperCase();
		String V_YYYY = request.getParameter("V_YYYY") == null || request.getParameter("V_YYYY").equals("") ? "" : request.getParameter("V_YYYY").toString().replaceAll("-","").substring(0, 4);

		if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYY);//V_YYYY
			cs.setString(4, V_BP_CD);//V_BP_CD
			cs.setString(5, V_BP_NM);//V_BP_NM
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, "");//V_BP_ITEM_CD
			cs.setString(8, V_ITEM_NM);//V_ITEM_NM
			cs.setString(9, "");//V_CP_NO
			cs.setString(10, "");//V_SEQ
			cs.setString(11, "");//V_FILE_NAME
			cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
			cs.setString(13, "");//V_MAIL
			cs.setString(14, "");//V_MAIL_CC
			cs.setString(15, V_BP_ALIAS);//V_PARAM1
			cs.setString(16, "");//V_PARAM2
			cs.setString(17, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(18);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));
				subObject.put("BP_ALIAS", rs.getString("BP_ALIAS"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S1")) {
			
			cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYY);//V_YYYY
			cs.setString(4, V_BP_CD);//V_BP_CD
			cs.setString(5, V_BP_NM);//V_BP_NM
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_BP_ITEM_CD
			cs.setString(8, "");//V_ITEM_NM
			cs.setString(9, "");//V_CP_NO
			cs.setString(10, "");//V_SEQ
			cs.setString(11, "");//V_FILE_NAME
			cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
			cs.setString(13, "");//V_MAIL
			cs.setString(14, "");//V_MAIL_CC
			cs.setString(15, "");//V_PARAM1
			cs.setString(16, "");//V_PARAM2
			cs.setString(17, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(18);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CP_NO", rs.getString("CP_NO"));
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_QTY", rs.getString("ITEM_QTY"));
				subObject.put("REQ_USR_NM", rs.getString("REQ_USR_NM"));
				subObject.put("REQ_DT", rs.getString("REQ_DT"));
				subObject.put("ADD_FILE", rs.getString("ADD_FILE"));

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
			String V_CP_NO = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {

					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					if (!V_TYPE.equals("C"))
						V_CP_NO = hashMap.get("CP_NO") == null ? "" : hashMap.get("CP_NO").toString();
					V_YYYY = hashMap.get("YYYY") == null ? "" : hashMap.get("YYYY").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_BP_ALIAS= hashMap.get("BP_ALIAS") == null ? "" : hashMap.get("BP_ALIAS").toString();
					String V_BP_ITEM_CD = hashMap.get("BP_ITEM_CD") == null ? "" : hashMap.get("BP_ITEM_CD").toString();
					
					if ((V_TYPE.equals("C")) && i == 0) {
						cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID
						cs.setString(2, "CI");//V_TYPE
						cs.setString(3, V_YYYY);//V_YYYY
						cs.setString(4, V_BP_CD);//V_BP_CD
						cs.setString(5, "");//V_BP_NM
						cs.setString(6, V_ITEM_CD);//V_ITEM_CD
						cs.setString(7, V_BP_ITEM_CD);//V_BP_ITEM_CD
						cs.setString(8, "");//V_ITEM_NM
						cs.setString(9, "");//V_CP_NO
						cs.setString(10, "");//V_SEQ
						cs.setString(11, "");//V_FILE_NAME
						cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
						cs.setString(13, "");//V_MAIL
						cs.setString(14, "");//V_MAIL_CC
						cs.setString(15, "");//V_PARAM1
						cs.setString(16, "");//V_PARAM2
						cs.setString(17, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(18);
						while (rs.next()) {
							V_CP_NO = rs.getString("CP_NO");
						}
					}
					
					cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYY);//V_YYYY
					cs.setString(4, V_BP_CD);//V_BP_CD
					cs.setString(5, "");//V_BP_NM
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD
					cs.setString(7, V_BP_ITEM_CD);//V_BP_ITEM_CD
					cs.setString(8, "");//V_ITEM_NM
					cs.setString(9, V_CP_NO);//V_CP_NO
					cs.setString(10, "");//V_SEQ
					cs.setString(11, "");//V_FILE_NAME
					cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
					cs.setString(13, "");//V_MAIL
					cs.setString(14, "");//V_MAIL_CC
					cs.setString(15, V_BP_ALIAS);//V_PARAM1
					cs.setString(16, "");//V_PARAM2
					cs.setString(17, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				if (!V_TYPE.equals("C"))
					V_CP_NO = jsondata.get("CP_NO") == null ? "" : jsondata.get("CP_NO").toString();
				V_YYYY = jsondata.get("YYYY") == null ? "" : jsondata.get("YYYY").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_BP_ALIAS = jsondata.get("BP_ALIAS") == null ? "" : jsondata.get("BP_ALIAS").toString();
				String V_BP_ITEM_CD = jsondata.get("BP_ITEM_CD") == null ? "" : jsondata.get("BP_ITEM_CD").toString();
				
				if (V_TYPE.equals("C")) {
					cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, "CI");//V_TYPE
					cs.setString(3, V_YYYY);//V_YYYY
					cs.setString(4, V_BP_CD);//V_BP_CD
					cs.setString(5, "");//V_BP_NM
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD
					cs.setString(7, V_BP_ITEM_CD);//V_BP_ITEM_CD
					cs.setString(8, "");//V_ITEM_NM
					cs.setString(9, "");//V_CP_NO
					cs.setString(10, "");//V_SEQ
					cs.setString(11, "");//V_FILE_NAME
					cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
					cs.setString(13, "");//V_MAIL
					cs.setString(14, "");//V_MAIL_CC
					cs.setString(15, "");//V_PARAM1
					cs.setString(16, "");//V_PARAM2
					cs.setString(17, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(18);
					while (rs.next()) {
						V_CP_NO = rs.getString("CP_NO");
					}
				}
				
				cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYY);//V_YYYY
				cs.setString(4, V_BP_CD);//V_BP_CD
				cs.setString(5, "");//V_BP_NM
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD
				cs.setString(7, V_BP_ITEM_CD);//V_BP_ITEM_CD
				cs.setString(8, "");//V_ITEM_NM
				cs.setString(9, V_CP_NO);//V_CP_NO
				cs.setString(10, "");//V_SEQ
				cs.setString(11, "");//V_FILE_NAME
				cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
				cs.setString(13, "");//V_MAIL
				cs.setString(14, "");//V_MAIL_CC
				cs.setString(15, V_BP_ALIAS);//V_PARAM1
				cs.setString(16, "");//V_PARAM2
				cs.setString(17, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_CP_NO);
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
		if (cs != null)
			try {
				cs.close();
			} catch (SQLException ex) {
			}
		if (cs2 != null)
			try {
				cs2.close();
			} catch (SQLException ex) {
			}
		if (rs != null)
			try {
				rs.close();
			} catch (SQLException ex) {
			}
		if (stmt != null)
			try {
				stmt.close();
			} catch (SQLException ex) {
			}
		if (conn != null)
			try {
				conn.close();
			} catch (SQLException ex) {
			}
	}
%>


