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
		String sql = "";
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO").toUpperCase();
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO").toUpperCase();
		String V_STD_DT = (request.getParameter("V_STD_DT") == null || request.getParameter("V_STD_DT").equals("null") || request.getParameter("V_STD_DT").equals("")) ? "" : request.getParameter("V_STD_DT").toString().substring(0, 10);
		
		if (V_TYPE.equals("SH")) {
			cs = conn.prepareCall("call USP_S_EX_FTA_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_INV_NO
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO
			cs.setString(5, V_STD_DT);//V_STD_DT
			cs.setString(6, "");//V_PARAM1
			cs.setString(7, "");//V_PARAM2
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("STD_DT", rs.getString("STD_DT"));
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("DISCHGE_PORT", rs.getString("DISCHGE_PORT"));
				subObject.put("VESSEL", rs.getString("VESSEL"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("OIL_YN", rs.getString("OIL_YN"));
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("FILE_NAME", rs.getString("FILE_NAME"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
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

		} if (V_TYPE.equals("SD")) {
			
			cs = conn.prepareCall("call USP_S_EX_FTA_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_INV_NO);//V_INV_NO
			cs.setString(4, "");//V_INVOICE_NO
			cs.setString(5, "");//V_STD_DT
			cs.setString(6, "");//V_PARAM1
			cs.setString(7, "");//V_PARAM2
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INV_SEQ", rs.getString("INV_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("NET_WGT", rs.getString("NET_WGT"));
				subObject.put("HS_CD", rs.getString("HS_CD"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				subObject.put("PALLET_QTY", rs.getString("PALLET_QTY"));
				subObject.put("GROSS_WGT", rs.getString("GROSS_WGT"));
				subObject.put("CIF_AMT", rs.getString("CIF_AMT"));
				subObject.put("FOB_AMT", rs.getString("FOB_AMT"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("CERT_NO", rs.getString("CERT_NO"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} /* else if (V_TYPE.equals("SYNC")) {
			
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
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					V_SYS_TYPE = hashMap.get("SYS_TYPE") == null ? "" : hashMap.get("SYS_TYPE").toString();
					V_PGM_ID = hashMap.get("PGM_ID") == null ? "" : hashMap.get("PGM_ID").toString();
					String V_PGM_SP = hashMap.get("PGM_SP") == null ? "" : hashMap.get("PGM_SP").toString();
					String V_JSP_NM = hashMap.get("JSP_NM") == null ? "" : hashMap.get("JSP_NM").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_S_EX_FTA_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_SYS_TYPE);//V_SYS_TYPE			
					cs.setString(4, V_UPPER_PGM_NM);//V_UPPER_PGM_NM			
					cs.setString(5, V_PGM_ID);//V_PGM_ID			
					cs.setString(6, V_PGM_NM);//V_PGM_NM			
					cs.setString(7, V_PGM_PATH);//V_PGM_PATH			
					cs.setString(8, V_PGM_SP);//V_PGM_SP
					cs.setString(9, V_USR_ID);//V_USR_ID
					cs.setString(10, V_JSP_NM);//V_JSP_NM
					cs.setString(11, V_REMARK);//V_REMARK
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				V_SYS_TYPE = jsondata.get("SYS_TYPE") == null ? "" : jsondata.get("SYS_TYPE").toString();
				V_PGM_ID = jsondata.get("PGM_ID") == null ? "" : jsondata.get("PGM_ID").toString();
				String V_PGM_SP = jsondata.get("PGM_SP") == null ? "" : jsondata.get("PGM_SP").toString();
				String V_JSP_NM = jsondata.get("JSP_NM") == null ? "" : jsondata.get("JSP_NM").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				cs = conn.prepareCall("call USP_S_EX_FTA_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_SYS_TYPE);//V_SYS_TYPE			
				cs.setString(4, V_UPPER_PGM_NM);//V_UPPER_PGM_NM			
				cs.setString(5, V_PGM_ID);//V_PGM_ID			
				cs.setString(6, V_PGM_NM);//V_PGM_NM			
				cs.setString(7, V_PGM_PATH);//V_PGM_PATH			
				cs.setString(8, V_PGM_SP);//V_PGM_SP
				cs.setString(9, V_USR_ID);//V_USR_ID
				cs.setString(10, V_JSP_NM);//V_JSP_NM
				cs.setString(11, V_REMARK);//V_REMARK
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
		} */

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


