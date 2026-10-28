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
		String V_MAST_PO_NO = request.getParameter("V_MAST_PO_NO") == null ? "" : request.getParameter("V_MAST_PO_NO").toUpperCase();
		String V_OFFER_NO = request.getParameter("V_OFFER_NO") == null ? "" : request.getParameter("V_OFFER_NO").toUpperCase();
		String V_PO_DT_FR = request.getParameter("W_PO_DT_FR") == null ? "" : request.getParameter("W_PO_DT_FR").substring(0, 10);
		String V_PO_DT_TO = request.getParameter("W_PO_DT_TO") == null ? "" : request.getParameter("W_PO_DT_TO").substring(0, 10);
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_PO_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_MAST_PO_NO);//V_MAST_PO_NO
			cs.setString(4, "");//V_PO_NO
			cs.setString(5, "");//V_PO_SEQ
			cs.setString(6, V_OFFER_NO);//V_OFFER_NO
			cs.setString(7, "");//V_OFFER_DT
			cs.setString(8, "");//V_PRICE
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(11, "");//V_PO_DT_FR
			cs.setString(12, "");//V_PO_DT_TO
			cs.setString(13, "");//V_LOADING_PORT
			cs.setString(14, "");//V_LOADING_DT
			cs.setString(15, "");//V_PAY_METH
			cs.setString(16, "");//V_IN_TERMS
			cs.setString(17, "");//V_TMP
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("OFFER_NO", rs.getString("OFFER_NO"));
				subObject.put("OFFER_DT", rs.getString("OFFER_DT"));
				subObject.put("MAST_PO_NO", rs.getString("MAST_PO_NO"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("DLVY_HOPE_DT", rs.getString("DLVY_HOPE_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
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

		} else if (V_TYPE.equals("SP")) {
			cs = conn.prepareCall("call USP_003_M_PO_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_MAST_PO_NO);//V_MAST_PO_NO
			cs.setString(4, "");//V_PO_NO
			cs.setString(5, "");//V_PO_SEQ
			cs.setString(6, "");//V_OFFER_NO
			cs.setString(7, "");//V_OFFER_DT
			cs.setString(8, "");//V_PRICE
			cs.setString(9, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(11, V_PO_DT_FR);//V_PO_DT_FR
			cs.setString(12, V_PO_DT_TO);//V_PO_DT_TO
			cs.setString(13, "");//V_LOADING_PORT
			cs.setString(14, "");//V_LOADING_DT
			cs.setString(15, "");//V_PAY_METH
			cs.setString(16, "");//V_IN_TERMS
			cs.setString(17, "");//V_TMP
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("MAST_PO_NO", rs.getString("MAST_PO_NO"));
				subObject.put("PO_DT", rs.getString("PO_DT"));
				subObject.put("TOT_PO_AMT", rs.getString("TOT_PO_AMT"));
				subObject.put("PO_TYPE", rs.getString("PO_TYPE"));
				subObject.put("PO_TYPE_NM", rs.getString("PO_TYPE_NM"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("PAY_METH_NM", rs.getString("PAY_METH_NM"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("IN_TERMS_NM", rs.getString("IN_TERMS_NM"));
				subObject.put("VAT_TYPE_NM", rs.getString("VAT_TYPE_NM"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("PO_CFM", rs.getString("PO_CFM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("PO_USR_NM", rs.getString("PO_USR_NM"));
				subObject.put("SO_NO", rs.getString("SO_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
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
					V_MAST_PO_NO = hashMap.get("MAST_PO_NO") == null ? "" : hashMap.get("MAST_PO_NO").toString();
					V_OFFER_NO = hashMap.get("OFFER_NO") == null ? "" : hashMap.get("OFFER_NO").toString();
					String V_PO_NO = hashMap.get("PO_NO") == null ? "" : hashMap.get("PO_NO").toString();
					String V_PO_SEQ = hashMap.get("PO_SEQ") == null ? "" : hashMap.get("PO_SEQ").toString();
					String V_OFFER_DT = (hashMap.get("OFFER_DT") == null || hashMap.get("OFFER_DT").equals("") || hashMap.get("OFFER_DT").equals("null")) ? "" : hashMap.get("OFFER_DT").toString().substring(0, 10);
					String V_PRICE = hashMap.get("PRICE") == null ? "" : hashMap.get("PRICE").toString();
					String V_LOADING_PORT = hashMap.get("LOADING_PORT") == null ? "" : hashMap.get("LOADING_PORT").toString();
					String V_LOADING_DT = (hashMap.get("LOADING_DT") == null || hashMap.get("LOADING_DT").equals("") || hashMap.get("LOADING_DT").equals("null")) ? "" : hashMap.get("LOADING_DT").toString().substring(0, 10);
					String V_PAY_METH = hashMap.get("PAY_METH") == null ? "" : hashMap.get("PAY_METH").toString();
					String V_IN_TERMS = hashMap.get("IN_TERMS") == null ? "" : hashMap.get("IN_TERMS").toString();

					cs = conn.prepareCall("call USP_003_M_PO_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_MAST_PO_NO);//V_MAST_PO_NO
					cs.setString(4, V_PO_NO);//V_PO_NO
					cs.setString(5, V_PO_SEQ);//V_PO_SEQ
					cs.setString(6, V_OFFER_NO);//V_OFFER_NO
					cs.setString(7, V_OFFER_DT);//V_OFFER_DT
					cs.setString(8, V_PRICE);//V_PRICE
					cs.setString(9, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(11, "");//V_PO_DT_FR
					cs.setString(12, "");//V_PO_DT_TO
					cs.setString(13, V_LOADING_PORT);//V_LOADING_PORT
					cs.setString(14, V_LOADING_DT);//V_LOADING_DT
					cs.setString(15, V_PAY_METH);//V_PAY_METH
					cs.setString(16, V_IN_TERMS);//V_IN_TERMS
					cs.setString(17, "");//V_TMP
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_MAST_PO_NO = jsondata.get("MAST_PO_NO") == null ? "" : jsondata.get("MAST_PO_NO").toString();
				V_OFFER_NO = jsondata.get("OFFER_NO") == null ? "" : jsondata.get("OFFER_NO").toString();
				String V_PO_NO = jsondata.get("PO_NO") == null ? "" : jsondata.get("PO_NO").toString();
				String V_PO_SEQ = jsondata.get("PO_SEQ") == null ? "" : jsondata.get("PO_SEQ").toString();
				String V_OFFER_DT = (jsondata.get("OFFER_DT") == null || jsondata.get("OFFER_DT").equals("") || jsondata.get("OFFER_DT").equals("null")) ? "" : jsondata.get("OFFER_DT").toString().substring(0, 10);
				String V_PRICE = jsondata.get("PRICE") == null ? "" : jsondata.get("PRICE").toString();
				String V_LOADING_PORT = jsondata.get("LOADING_PORT") == null ? "" : jsondata.get("LOADING_PORT").toString();
				String V_LOADING_DT = (jsondata.get("LOADING_DT") == null || jsondata.get("LOADING_DT").equals("") || jsondata.get("LOADING_DT").equals("null")) ? "" : jsondata.get("LOADING_DT").toString().substring(0, 10);
				String V_PAY_METH = jsondata.get("PAY_METH") == null ? "" : jsondata.get("PAY_METH").toString();
				String V_IN_TERMS = jsondata.get("IN_TERMS") == null ? "" : jsondata.get("IN_TERMS").toString();
				
				cs = conn.prepareCall("call USP_003_M_PO_OFFER_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_MAST_PO_NO);//V_MAST_PO_NO
				cs.setString(4, V_PO_NO);//V_PO_NO
				cs.setString(5, V_PO_SEQ);//V_PO_SEQ
				cs.setString(6, V_OFFER_NO);//V_OFFER_NO
				cs.setString(7, V_OFFER_DT);//V_OFFER_DT
				cs.setString(8, V_PRICE);//V_PRICE
				cs.setString(9, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(11, "");//V_PO_DT_FR
				cs.setString(12, "");//V_PO_DT_TO
				cs.setString(13, V_LOADING_PORT);//V_LOADING_PORT
				cs.setString(14, V_LOADING_DT);//V_LOADING_DT
				cs.setString(15, V_PAY_METH);//V_PAY_METH
				cs.setString(16, V_IN_TERMS);//V_IN_TERMS
				cs.setString(17, "");//V_TMP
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


