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

<%@page import="java.net.*"%>
<%@page import="java.io.*"%>
<%@page import="java.lang.reflect.InvocationTargetException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Properties"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO").toUpperCase();
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO").toUpperCase();
		String V_INSRT_USR_NM = request.getParameter("V_INSRT_USR_NM") == null ? "" : request.getParameter("V_INSRT_USR_NM").toUpperCase();
		String V_ETD_FR = (request.getParameter("V_ETD_FR") == null || request.getParameter("V_ETD_FR").equals("null") || request.getParameter("V_ETD_FR").equals("")) ? "" : request.getParameter("V_ETD_FR").toString().substring(0, 10);
		String V_ETD_TO = (request.getParameter("V_ETD_TO") == null || request.getParameter("V_ETD_TO").equals("null") || request.getParameter("V_ETD_TO").equals("")) ? "" : request.getParameter("V_ETD_TO").toString().substring(0, 10);
		String V_CFM_DT_FR = (request.getParameter("V_CFM_DT_FR") == null || request.getParameter("V_CFM_DT_FR").equals("null") || request.getParameter("V_CFM_DT_FR").equals("")) ? "" : request.getParameter("V_CFM_DT_FR").toString().substring(0, 10);
		String V_CFM_DT_TO = (request.getParameter("V_CFM_DT_TO") == null || request.getParameter("V_CFM_DT_TO").equals("null") || request.getParameter("V_CFM_DT_TO").equals("")) ? "" : request.getParameter("V_CFM_DT_TO").toString().substring(0, 10);
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();
		String V_CNTR_NO = request.getParameter("V_CNTR_NO") == null ? "" : request.getParameter("V_CNTR_NO").toUpperCase();

		if (V_TYPE.equals("TS")) {
			cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_BP_CD);//V_BP_CD 
			cs.setString(6, V_BP_NM);//V_BP_NM 
			cs.setString(7, V_PO_NO);//V_PO_NO
			cs.setString(8, V_S_BP_CD);//V_CNTR_NO 
			cs.setString(9, V_S_BP_NM);//V_MAST_BL_NO 
			cs.setString(10, V_BL_DOC_NO);//V_BL_DOC_NO
			cs.setString(11, V_ETD_FR);//V_ETD_FR 
			cs.setString(12, V_ETD_TO);//V_ETD_TO 
			cs.setString(13, "");//V_ETD
			cs.setString(14, "");//V_ETA 
			cs.setString(15, "");//V_ED_DOC_NO 
			cs.setString(16, "");//V_ED_DT
			cs.setString(17, "");//V_INS_DOC_NO 
			cs.setString(18, V_INSRT_USR_NM);//V_INSRT_USR_NM 
			cs.setString(19, "");//V_PARAM1 
			cs.setString(20, V_CNTR_NO);//V_PARAM2 
			cs.setString(21, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(22);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("OFFER_CD", rs.getString("OFFER_CD"));
				subObject.put("MAST_BL_NO", rs.getString("MAST_BL_NO"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ETA", rs.getString("ETA"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("OIL_YN", rs.getString("OIL_YN"));
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("FILE_CNT", rs.getString("FILE_CNT"));
				subObject.put("CO_FILE_CNT", rs.getString("CO_FILE_CNT"));
				subObject.put("CFM_FINAL", rs.getString("CFM_FINAL"));
				subObject.put("ASN_SEND_YN", rs.getString("ASN_SEND_YN"));
				subObject.put("CC_YN", rs.getString("CC_YN"));
				subObject.put("CNTR_NO", rs.getString("CNTR_NO"));
				subObject.put("CNTR_MAP_YN", rs.getString("CNTR_MAP_YN"));
				subObject.put("INV_AMOUNT", rs.getString("INV_AMOUNT"));
				subObject.put("FORW_BP_CD", rs.getString("FORW_BP_CD"));
				subObject.put("INSRT_USR_NM", rs.getString("INSRT_USR_NM"));
				subObject.put("LAST_SEND_DT", rs.getString("LAST_SEND_DT"));
				subObject.put("INSRT_USR_ID", rs.getString("INSRT_USR_ID"));
				subObject.put("TRK_STATUS", rs.getString("TRK_STATUS"));
				subObject.put("ARV_YN", rs.getString("ARV_YN"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("FORW_BP_NM", rs.getString("FORW_BP_NM"));
				subObject.put("CNTR_SZTP", rs.getString("CNTR_SZTP"));
				subObject.put("VESSEL", rs.getString("VESSEL"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T4S")) {
			cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, V_INV_NO);//V_INV_NO 
			cs.setString(4, "");//V_INVOICE_NO 
			cs.setString(5, "");//V_BP_CD 
			cs.setString(6, "");//V_BP_NM 
			cs.setString(7, "");//V_PO_NO 
			cs.setString(8, "");//V_CNTR_NO 
			cs.setString(9, "");//V_MAST_BL_NO 
			cs.setString(10, "");//V_BL_DOC_NO
			cs.setString(11, "");//V_ETD_FR 
			cs.setString(12, "");//V_ETD_TO 
			cs.setString(13, "");//V_ETD
			cs.setString(14, "");//V_ETA 
			cs.setString(15, "");//V_ED_DOC_NO 
			cs.setString(16, "");//V_ED_DT
			cs.setString(17, "");//V_INS_DOC_NO 
			cs.setString(18, "");//V_INSRT_USR_NM 
			cs.setString(19, "");//V_PARAM1 
			cs.setString(20, "");//V_PARAM2 
			cs.setString(21, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(22);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("CNTR_NO", rs.getString("CNTR_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("AMT", rs.getString("AMT"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("HS_CD", rs.getString("HS_CD"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("T4S_ALL")) {
			cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_BP_CD);//V_BP_CD 
			cs.setString(6, V_BP_NM);//V_BP_NM 
			cs.setString(7, V_PO_NO);//V_PO_NO
			cs.setString(8, V_S_BP_CD);//V_CNTR_NO 
			cs.setString(9, V_S_BP_NM);//V_MAST_BL_NO 
			cs.setString(10, V_BL_DOC_NO);//V_BL_DOC_NO
			cs.setString(11, V_ETD_FR);//V_ETD_FR 
			cs.setString(12, V_ETD_TO);//V_ETD_TO 
			cs.setString(13, "");//V_ETD
			cs.setString(14, "");//V_ETA 
			cs.setString(15, "");//V_ED_DOC_NO 
			cs.setString(16, "");//V_ED_DT
			cs.setString(17, "");//V_INS_DOC_NO 
			cs.setString(18, V_INSRT_USR_NM);//V_INSRT_USR_NM 
			cs.setString(19, "");//V_PARAM1 
			cs.setString(20, V_CNTR_NO);//V_PARAM2 
			cs.setString(21, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(22);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("CNTR_NO", rs.getString("CNTR_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("AMT", rs.getString("AMT"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("HS_CD", rs.getString("HS_CD"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T1S") || V_TYPE.equals("T2S") || V_TYPE.equals("T3S") || V_TYPE.equals("T1S_N") || V_TYPE.equals("T2S_N") || V_TYPE.equals("T3S_N")) {
			cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_BP_CD);//V_BP_CD 
			cs.setString(6, V_BP_NM);//V_BP_NM 
			cs.setString(7, "");//V_PO_NO 
			cs.setString(8, V_S_BP_CD);//V_CNTR_NO 
			cs.setString(9, V_S_BP_NM);//V_MAST_BL_NO 
			cs.setString(10, "");//V_BL_DOC_NO
			cs.setString(11, V_CFM_DT_FR);//V_ETD_FR 
			cs.setString(12, V_CFM_DT_TO);//V_ETD_TO 
			cs.setString(13, "");//V_ETD
			cs.setString(14, "");//V_ETA 
			cs.setString(15, "");//V_ED_DOC_NO 
			cs.setString(16, "");//V_ED_DT
			cs.setString(17, "");//V_INS_DOC_NO 
			cs.setString(18, V_INSRT_USR_NM);//V_INSRT_USR_NM 
			cs.setString(19, "");//V_PARAM1 
			cs.setString(20, V_CNTR_NO);//V_PARAM2 
			cs.setString(21, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(22);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("CFM_DT", rs.getString("CFM_DT"));
				subObject.put("OIL_YN", rs.getString("OIL_YN"));
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("FILE_CNT", rs.getString("FILE_CNT"));
				subObject.put("INSRT_USR_NM", rs.getString("INSRT_USR_NM"));
				if(V_TYPE.equals("T1S") || V_TYPE.equals("T1S_N")) {
					subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
					subObject.put("ED_DT", rs.getString("ED_DT"));
					subObject.put("HSNET_FILE_CNT", rs.getString("HSNET_FILE_CNT"));
					subObject.put("CFM_EXP", rs.getString("CFM_EXP"));
					subObject.put("EXP_YN", rs.getString("EXP_YN"));
					subObject.put("EXP_GL_NO", rs.getString("EXP_GL_NO"));
				} else if (V_TYPE.equals("T2S") || V_TYPE.equals("T2S_N")) {
					subObject.put("INS_DOC_NO", rs.getString("INS_DOC_NO"));
					subObject.put("CFM_INS", rs.getString("CFM_INS"));
					subObject.put("INS_GL_NO", rs.getString("INS_GL_NO"));
				} else if (V_TYPE.equals("T3S") || V_TYPE.equals("T3S_N")) {
					subObject.put("CNTR_NO", rs.getString("CNTR_NO"));
					subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
					subObject.put("MAST_BL_NO", rs.getString("MAST_BL_NO"));
					subObject.put("ETD", rs.getString("ETD"));
					subObject.put("ETA", rs.getString("ETA"));
					subObject.put("OFFER_CD", rs.getString("OFFER_CD"));
					subObject.put("CFM_BL", rs.getString("CFM_BL"));
					subObject.put("FILE_CNT2", rs.getString("FILE_CNT2"));
					subObject.put("FORW_BP_NM", rs.getString("FORW_BP_NM"));
					subObject.put("FORW_GL_NO", rs.getString("FORW_GL_NO"));
				}
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("TYPE")) {
			String sql = "";
			sql += " SELECT CASE WHEN C.BP_CD IS NOT NULL THEN 'D' ELSE NVL(B.BP_TYPE,'E') END BP_TYPE ";
			sql += " FROM Z_USR_INFO_HSPF A ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.BP_CD = B.BP_CD ";
			sql += " LEFT OUTER JOIN M_IMP_CHK_CORP_TOT_HSPF C ";
			sql += " ON A.COMP_ID = C.COMP_ID ";
			sql += " AND A.BP_CD = C.BP_CD ";
			sql += " AND C.OVERSEA_YN = 'Y' ";
			sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
			sql += " AND A.USR_ID = '" + V_USR_ID + "' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_TYPE", rs.getString("BP_TYPE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.contains("CFM")) {
			cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, V_INV_NO);//V_INV_NO 
			cs.setString(4, "");//V_INVOICE_NO 
			cs.setString(5, V_BP_CD);//V_BP_CD 
			cs.setString(6, "");//V_BP_NM 
			cs.setString(7, "");//V_PO_NO 
			cs.setString(8, "");//V_CNTR_NO 
			cs.setString(9, "");//V_MAST_BL_NO 
			cs.setString(10, "");//V_BL_DOC_NO
			cs.setString(11, "");//V_ETD_FR 
			cs.setString(12, "");//V_ETD_TO 
			cs.setString(13, "");//V_ETD
			cs.setString(14, "");//V_ETA 
			cs.setString(15, "");//V_ED_DOC_NO 
			cs.setString(16, "");//V_ED_DT
			cs.setString(17, "");//V_INS_DOC_NO 
			cs.setString(18, "");//V_INSRT_USR_NM 
			cs.setString(19, "");//V_PARAM1 
			cs.setString(20, "");//V_PARAM2 
			cs.setString(21, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(22);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("FINISH_YN", rs.getString("FINISH_YN"));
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
					V_INV_NO = hashMap.get("INV_NO") == null ? "" : hashMap.get("INV_NO").toString();
					V_INVOICE_NO = hashMap.get("INVOICE_NO") == null ? "" : hashMap.get("INVOICE_NO").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_ED_DOC_NO = hashMap.get("ED_DOC_NO") == null ? "" : hashMap.get("ED_DOC_NO").toString();
					String V_ED_DT = hashMap.get("ED_DT") == null ? "" : hashMap.get("ED_DT").toString().toString().substring(0, 10);
					String V_INS_DOC_NO = hashMap.get("INS_DOC_NO") == null ? "" : hashMap.get("INS_DOC_NO").toString();
					V_BL_DOC_NO = hashMap.get("BL_DOC_NO") == null ? "" : hashMap.get("BL_DOC_NO").toString().toUpperCase();
					String V_MAST_BL_NO = hashMap.get("MAST_BL_NO") == null ? "" : hashMap.get("MAST_BL_NO").toString().toUpperCase();
					String V_ETD = hashMap.get("ETD") == null ? "" : hashMap.get("ETD").toString().toString().substring(0, 10);
					String V_ETA = hashMap.get("ETA") == null ? "" : hashMap.get("ETA").toString().toString().substring(0, 10);
					V_CNTR_NO = hashMap.get("CNTR_NO") == null ? "" : hashMap.get("CNTR_NO").toString().toString();
					String V_OFFER_CD = hashMap.get("OFFER_CD") == null ? "" : hashMap.get("OFFER_CD").toString().toString();

					cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE 
					cs.setString(2, V_COMP_ID);//V_COMP_ID 
					cs.setString(3, V_INV_NO);//V_INV_NO 
					cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
					cs.setString(5, V_BP_CD);//V_BP_CD 
					cs.setString(6, V_BP_NM);//V_BP_NM 
					cs.setString(7, "");//V_PO_NO 
					cs.setString(8, V_CNTR_NO);//V_CNTR_NO 
					cs.setString(9, V_MAST_BL_NO);//V_MAST_BL_NO 
					cs.setString(10, V_BL_DOC_NO);//V_BL_DOC_NO
					cs.setString(11, "");//V_ETD_FR 
					cs.setString(12, "");//V_ETD_TO 
					cs.setString(13, V_ETD);//V_ETD
					cs.setString(14, V_ETA);//V_ETA 
					cs.setString(15, V_ED_DOC_NO);//V_ED_DOC_NO 
					cs.setString(16, V_ED_DT);//V_ED_DT
					cs.setString(17, V_INS_DOC_NO);//V_INS_DOC_NO 
					cs.setString(18, "");//V_INSRT_USR_NM 
					cs.setString(19, V_OFFER_CD);//V_OFFER_CD 
					cs.setString(20, "");//V_PARAM2 
					cs.setString(21, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("success");
					pw.flush();
					pw.close();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_INV_NO = jsondata.get("INV_NO") == null ? "" : jsondata.get("INV_NO").toString();
				V_INVOICE_NO = jsondata.get("INVOICE_NO") == null ? "" : jsondata.get("INVOICE_NO").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_ED_DOC_NO = jsondata.get("ED_DOC_NO") == null ? "" : jsondata.get("ED_DOC_NO").toString();
				String V_ED_DT = jsondata.get("ED_DT") == null ? "" : jsondata.get("ED_DT").toString().toString().substring(0, 10);
				String V_INS_DOC_NO = jsondata.get("INS_DOC_NO") == null ? "" : jsondata.get("INS_DOC_NO").toString();
				V_BL_DOC_NO = jsondata.get("BL_DOC_NO") == null ? "" : jsondata.get("BL_DOC_NO").toString().toUpperCase();
				String V_MAST_BL_NO = jsondata.get("MAST_BL_NO") == null ? "" : jsondata.get("MAST_BL_NO").toString().toUpperCase();
				String V_ETD = jsondata.get("ETD") == null ? "" : jsondata.get("ETD").toString().toString().substring(0, 10);
				String V_ETA = jsondata.get("ETA") == null ? "" : jsondata.get("ETA").toString().toString().substring(0, 10);
				V_CNTR_NO = jsondata.get("CNTR_NO") == null ? "" : jsondata.get("CNTR_NO").toString();
				String V_OFFER_CD = jsondata.get("OFFER_CD") == null ? "" : jsondata.get("OFFER_CD").toString();

				cs = conn.prepareCall("call USP_S_BL_DOC_SHARE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE 
				cs.setString(2, V_COMP_ID);//V_COMP_ID 
				cs.setString(3, V_INV_NO);//V_INV_NO 
				cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
				cs.setString(5, V_BP_CD);//V_BP_CD 
				cs.setString(6, V_BP_NM);//V_BP_NM 
				cs.setString(7, "");//V_PO_NO 
				cs.setString(8, V_CNTR_NO);//V_CNTR_NO 
				cs.setString(9, V_MAST_BL_NO);//V_MAST_BL_NO 
				cs.setString(10, V_BL_DOC_NO);//V_BL_DOC_NO
				cs.setString(11, "");//V_ETD_FR 
				cs.setString(12, "");//V_ETD_TO 
				cs.setString(13, V_ETD);//V_ETD
				cs.setString(14, V_ETA);//V_ETA 
				cs.setString(15, V_ED_DOC_NO);//V_ED_DOC_NO 
				cs.setString(16, V_ED_DT);//V_ED_DT
				cs.setString(17, V_INS_DOC_NO);//V_INS_DOC_NO 
				cs.setString(18, "");//V_INSRT_USR_NM 
				cs.setString(19, V_OFFER_CD);//V_OFFER_CD 
				cs.setString(20, "");//V_PARAM2 
				cs.setString(21, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(22, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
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
		if (cs2 != null) try {
			cs2.close();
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


