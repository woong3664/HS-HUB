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
		String V_OFFER_NO = request.getParameter("V_OFFER_NO") == null ? "" : request.getParameter("V_OFFER_NO").toUpperCase();
		String V_PO_DT_FR = request.getParameter("W_PO_DT_FR") == null ? "" : request.getParameter("W_PO_DT_FR").substring(0, 10);
		String V_PO_DT_TO = request.getParameter("W_PO_DT_TO") == null ? "" : request.getParameter("W_PO_DT_TO").substring(0, 10);
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("SH")) {
			cs = conn.prepareCall("call USP_003_M_CR_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_OFFER_NO);//V_OFFER_NO
			cs.setString(4, "");//V_SEQ
			cs.setString(5, "");//V_OFFER_DT
			cs.setString(6, "");//V_BP_CD
			cs.setString(7, "");//V_LOADING_DT
			cs.setString(8, "");//V_LOADING_PORT
			cs.setString(9, "");//V_PAY_METH
			cs.setString(10, "");//V_IN_TERMS
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_QTY
			cs.setString(13, "");//V_PRICE
			cs.setString(14, "");//V_AMOUNT
			cs.setString(15, "");//V_PO_DT_FR
			cs.setString(16, "");//V_PO_DT_TO
			cs.setString(17, "");//V_TMP
			cs.setString(18, "");//V_TMP2
			cs.setString(19, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("OFFER_NO", rs.getString("OFFER_NO"));
				subObject.put("OFFER_DT", rs.getString("OFFER_DT"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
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
			cs = conn.prepareCall("call USP_003_M_CR_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_OFFER_NO);//V_OFFER_NO
			cs.setString(4, "");//V_SEQ
			cs.setString(5, "");//V_OFFER_DT
			cs.setString(6, "");//V_BP_CD
			cs.setString(7, "");//V_LOADING_DT
			cs.setString(8, "");//V_LOADING_PORT
			cs.setString(9, "");//V_PAY_METH
			cs.setString(10, "");//V_IN_TERMS
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_QTY
			cs.setString(13, "");//V_PRICE
			cs.setString(14, "");//V_AMOUNT
			cs.setString(15, "");//V_PO_DT_FR
			cs.setString(16, "");//V_PO_DT_TO
			cs.setString(17, "");//V_TMP
			cs.setString(18, "");//V_TMP2
			cs.setString(19, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("OFFER_NO", rs.getString("OFFER_NO"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("AMOUNT", rs.getString("AMOUNT"));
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

		} else if (V_TYPE.equals("SP")) {
			cs = conn.prepareCall("call USP_003_M_CR_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_OFFER_NO
			cs.setString(4, "");//V_SEQ
			cs.setString(5, "");//V_OFFER_DT
			cs.setString(6, "");//V_BP_CD
			cs.setString(7, "");//V_LOADING_DT
			cs.setString(8, "");//V_LOADING_PORT
			cs.setString(9, "");//V_PAY_METH
			cs.setString(10, "");//V_IN_TERMS
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_QTY
			cs.setString(13, "");//V_PRICE
			cs.setString(14, "");//V_AMOUNT
			cs.setString(15, V_PO_DT_FR);//V_PO_DT_FR
			cs.setString(16, V_PO_DT_TO);//V_PO_DT_TO
			cs.setString(17, "");//V_TMP
			cs.setString(18, "");//V_TMP2
			cs.setString(19, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("OFFER_NO", rs.getString("OFFER_NO"));
				subObject.put("OFFER_DT", rs.getString("OFFER_DT"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("IH")) {
			String V_OFFER_NO2 = "";
			
			String V_OFFER_DT = request.getParameter("V_OFFER_DT") == null ? "" : request.getParameter("V_OFFER_DT").substring(0, 10);;
			String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
			String V_LOADING_DT = request.getParameter("V_LOADING_DT") == null ? "" : request.getParameter("V_LOADING_DT").substring(0, 10);
			String V_LOADING_PORT = request.getParameter("V_LOADING_PORT") == null ? "" : request.getParameter("V_LOADING_PORT").toUpperCase();
			String V_PAY_METH = request.getParameter("V_PAY_METH") == null ? "" : request.getParameter("V_PAY_METH").toUpperCase();
			String V_IN_TERMS = request.getParameter("V_IN_TERMS") == null ? "" : request.getParameter("V_IN_TERMS").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_M_CR_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_OFFER_NO);//V_OFFER_NO
			cs.setString(4, "");//V_SEQ
			cs.setString(5, V_OFFER_DT);//V_OFFER_DT
			cs.setString(6, V_BP_CD);//V_BP_CD
			cs.setString(7, V_LOADING_DT);//V_LOADING_DT
			cs.setString(8, V_LOADING_PORT);//V_LOADING_PORT
			cs.setString(9, V_PAY_METH);//V_PAY_METH
			cs.setString(10, V_IN_TERMS);//V_IN_TERMS
			cs.setString(11, "");//V_ITEM_CD
			cs.setString(12, "");//V_QTY
			cs.setString(13, "");//V_PRICE
			cs.setString(14, "");//V_AMOUNT
			cs.setString(15, "");//V_PO_DT_FR
			cs.setString(16, "");//V_PO_DT_TO
			cs.setString(17, "");//V_TMP
			cs.setString(18, "");//V_TMP2
			cs.setString(19, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(20);
			if (rs.next()) {
				V_OFFER_NO2 = rs.getString("OFFER_NO");
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_OFFER_NO2);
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
					V_OFFER_NO = hashMap.get("OFFER_NO") == null ? "" : hashMap.get("OFFER_NO").toString();
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
					String V_PRICE = hashMap.get("PRICE") == null ? "" : hashMap.get("PRICE").toString();
					String V_AMOUNT = hashMap.get("AMOUNT") == null ? "" : hashMap.get("AMOUNT").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_003_M_CR_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_OFFER_NO);//V_OFFER_NO
					cs.setString(4, V_SEQ);//V_SEQ
					cs.setString(5, "");//V_OFFER_DT
					cs.setString(6, "");//V_BP_CD
					cs.setString(7, "");//V_LOADING_DT
					cs.setString(8, "");//V_LOADING_PORT
					cs.setString(9, "");//V_PAY_METH
					cs.setString(10, "");//V_IN_TERMS
					cs.setString(11, V_ITEM_CD);//V_ITEM_CD
					cs.setString(12, V_QTY);//V_QTY
					cs.setString(13, V_PRICE);//V_PRICE
					cs.setString(14, V_AMOUNT);//V_AMOUNT
					cs.setString(15, "");//V_PO_DT_FR
					cs.setString(16, "");//V_PO_DT_TO
					cs.setString(17, V_REMARK);//V_REMARK
					cs.setString(18, "");//V_TMP
					cs.setString(19, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_OFFER_NO = jsondata.get("OFFER_NO") == null ? "" : jsondata.get("OFFER_NO").toString();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				String V_PRICE = jsondata.get("PRICE") == null ? "" : jsondata.get("PRICE").toString();
				String V_AMOUNT = jsondata.get("AMOUNT") == null ? "" : jsondata.get("AMOUNT").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				
				cs = conn.prepareCall("call USP_003_M_CR_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_OFFER_NO);//V_OFFER_NO
				cs.setString(4, V_SEQ);//V_SEQ
				cs.setString(5, "");//V_OFFER_DT
				cs.setString(6, "");//V_BP_CD
				cs.setString(7, "");//V_LOADING_DT
				cs.setString(8, "");//V_LOADING_PORT
				cs.setString(9, "");//V_PAY_METH
				cs.setString(10, "");//V_IN_TERMS
				cs.setString(11, V_ITEM_CD);//V_ITEM_CD
				cs.setString(12, V_QTY);//V_QTY
				cs.setString(13, V_PRICE);//V_PRICE
				cs.setString(14, V_AMOUNT);//V_AMOUNT
				cs.setString(15, "");//V_PO_DT_FR
				cs.setString(16, "");//V_PO_DT_TO
				cs.setString(17, V_REMARK);//V_REMARK
				cs.setString(18, "");//V_TMP
				cs.setString(19, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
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


