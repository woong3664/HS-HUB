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
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.LinkOption"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>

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
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO").toUpperCase();
		String V_TEMP_GL_NO = request.getParameter("V_TEMP_GL_NO") == null ? "" : request.getParameter("V_TEMP_GL_NO").toUpperCase();
		String V_BP_TYPE = request.getParameter("V_BP_TYPE") == null ? "" : request.getParameter("V_BP_TYPE").toUpperCase();
		String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO").toUpperCase();
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_CFM_DT = (request.getParameter("V_CFM_DT") == null || request.getParameter("V_CFM_DT").equals("null") || request.getParameter("V_CFM_DT").equals("")) ? "" : request.getParameter("V_CFM_DT").toString().substring(0, 10);
		String V_YYYYMM = (request.getParameter("V_YYYYMM") == null || request.getParameter("V_YYYYMM").equals("null") || request.getParameter("V_YYYYMM").equals("")) ? "" : request.getParameter("V_YYYYMM").toString().substring(0, 10);
		String V_TEMP_GL_DT = request.getParameter("V_TEMP_GL_DT") == null ? "" : request.getParameter("V_TEMP_GL_DT");
		String V_DEPT_CD = request.getParameter("V_DEPT_CD") == null ? "" : request.getParameter("V_DEPT_CD").toUpperCase();
		String V_PAY_PLAN_DT = (request.getParameter("V_PAY_PLAN_DT") == null || request.getParameter("V_PAY_PLAN_DT").equals("null") || request.getParameter("V_PAY_PLAN_DT").equals("")) ? "" : request.getParameter("V_PAY_PLAN_DT").toString().substring(0, 10);//결재예정일
		//String V_CFM_DT_TO = (request.getParameter("V_CFM_DT_TO") == null || request.getParameter("V_CFM_DT_TO").equals("null") || request.getParameter("V_CFM_DT_TO").equals("")) ? "" : request.getParameter("V_CFM_DT_TO").toString().substring(0, 10);
		
		if (V_TYPE.equals("T1S") || V_TYPE.equals("T1S_N")) {
			cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(6, "");//V_S_BP_NM 
			cs.setString(7, V_CFM_DT);//V_CFM_DT 
			cs.setString(8, "");//V_CFM_DT_TO 
			cs.setString(9, "");//V_TEMP_GL_NO 
			cs.setString(10, "");//V_PRM_RATES
			cs.setString(11, "");//V_PRM_AMT 
			cs.setString(12, "");//V_TOT_AMT 
			cs.setString(13, "");//V_XCHG_RT 
			cs.setString(14, "");//V_ZERO_1 
			cs.setString(15, "");//V_ZERO_2 
			cs.setString(16, "");//V_ZERO_3 
			cs.setString(17, "");//V_ZERO_4 
			cs.setString(18, "");//V_ZERO_5 
			cs.setString(19, "");//V_ZERO_6 
			cs.setString(20, "");//V_ZERO_7 
			cs.setString(21, "");//V_ZERO_8 
			cs.setString(22, "");//V_ZERO_9 
			cs.setString(23, "");//V_ZERO_10 
			cs.setString(24, "");//V_ZERO_11 
			cs.setString(25, "");//V_ZERO_12 
			cs.setString(26, "");//V_ZERO_13 
			cs.setString(27, "");//V_ZERO_14 
			cs.setString(28, "");//V_ZERO_15 
			cs.setString(29, "");//V_ZERO_16 
			cs.setString(30, "");//V_VAT_1 
			cs.setString(31, "");//V_VAT_2 
			cs.setString(32, "");//V_VAT_3 
			cs.setString(33, "");//V_VAT_4 
			cs.setString(34, "");//V_VAT_5 
			cs.setString(35, "");//V_VAT_6 
			cs.setString(36, "");//V_VAT_7 
			cs.setString(37, "");//V_VAT_8 
			cs.setString(38, "");//V_VAT_9 
			cs.setString(39, "");//V_ETC 
			cs.setString(40, "");//V_TAX_AMT
			cs.setString(41, "");//V_TEMP1
			cs.setString(42, "");//V_TEMP2
			cs.setString(43, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(44);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ED_DT", rs.getString("ED_DT"));
				subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
				subObject.put("FOB_ITEM_NM", rs.getString("FOB_ITEM_NM"));
				subObject.put("FOB_AMT", rs.getString("FOB_AMT"));
				subObject.put("FOB_LOC_AMT", rs.getString("FOB_LOC_AMT"));
				subObject.put("PACK_QTY", rs.getString("PACK_QTY"));
				subObject.put("FEES", rs.getString("FEES"));
				subObject.put("VAT_AMT", rs.getString("VAT_AMT"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("ERP_GL_NO", rs.getString("ERP_GL_NO"));
				subObject.put("LINE_CD", rs.getString("LINE_CD"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		}
		else if (V_TYPE.equals("T2S") || V_TYPE.equals("T2S_N")) {
			cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(6, "");//V_S_BP_NM 
			cs.setString(7, V_CFM_DT);//V_CFM_DT 
			cs.setString(8, "");//V_CFM_DT_TO 
			cs.setString(9, "");//V_TEMP_GL_NO 
			cs.setString(10, "");//V_PRM_RATES
			cs.setString(11, "");//V_PRM_AMT 
			cs.setString(12, "");//V_TOT_AMT 
			cs.setString(13, "");//V_XCHG_RT 
			cs.setString(14, "");//V_ZERO_1 
			cs.setString(15, "");//V_ZERO_2 
			cs.setString(16, "");//V_ZERO_3 
			cs.setString(17, "");//V_ZERO_4 
			cs.setString(18, "");//V_ZERO_5 
			cs.setString(19, "");//V_ZERO_6 
			cs.setString(20, "");//V_ZERO_7 
			cs.setString(21, "");//V_ZERO_8 
			cs.setString(22, "");//V_ZERO_9 
			cs.setString(23, "");//V_ZERO_10 
			cs.setString(24, "");//V_ZERO_11 
			cs.setString(25, "");//V_ZERO_12 
			cs.setString(26, "");//V_ZERO_13 
			cs.setString(27, "");//V_ZERO_14 
			cs.setString(28, "");//V_ZERO_15 
			cs.setString(29, "");//V_ZERO_16 
			cs.setString(30, "");//V_VAT_1 
			cs.setString(31, "");//V_VAT_2 
			cs.setString(32, "");//V_VAT_3 
			cs.setString(33, "");//V_VAT_4 
			cs.setString(34, "");//V_VAT_5 
			cs.setString(35, "");//V_VAT_6 
			cs.setString(36, "");//V_VAT_7 
			cs.setString(37, "");//V_VAT_8 
			cs.setString(38, "");//V_VAT_9 
			cs.setString(39, "");//V_ETC 
			cs.setString(40, "");//V_TAX_AMT
			cs.setString(41, "");//V_TEMP1
			cs.setString(42, "");//V_TEMP2
			cs.setString(43, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(44);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("CFM_DT", rs.getString("CFM_DT"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("PRM_RATES", rs.getString("PRM_RATES"));
				subObject.put("PRM_AMT", rs.getString("PRM_AMT"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("ERP_GL_NO", rs.getString("ERP_GL_NO"));
				subObject.put("LINE_CD", rs.getString("LINE_CD"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("INS_DOC_NO", rs.getString("INS_DOC_NO"));
				subObject.put("FILE_NAME", rs.getString("FILE_NAME"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("INS_REMARK", rs.getString("INS_REMARK"));
				subObject.put("INS_DOC_AMT", rs.getString("INS_DOC_AMT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T3S") || V_TYPE.equals("T3S_N")) {
			cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(6, "");//V_S_BP_NM 
			cs.setString(7, V_CFM_DT);//V_CFM_DT 
			cs.setString(8, "");//V_CFM_DT_TO 
			cs.setString(9, "");//V_TEMP_GL_NO 
			cs.setString(10, "");//V_PRM_RATES
			cs.setString(11, "");//V_PRM_AMT 
			cs.setString(12, "");//V_TOT_AMT 
			cs.setString(13, "");//V_XCHG_RT 
			cs.setString(14, "");//V_ZERO_1 
			cs.setString(15, "");//V_ZERO_2 
			cs.setString(16, "");//V_ZERO_3 
			cs.setString(17, "");//V_ZERO_4 
			cs.setString(18, "");//V_ZERO_5 
			cs.setString(19, "");//V_ZERO_6 
			cs.setString(20, "");//V_ZERO_7 
			cs.setString(21, "");//V_ZERO_8 
			cs.setString(22, "");//V_ZERO_9 
			cs.setString(23, "");//V_ZERO_10 
			cs.setString(24, "");//V_ZERO_11 
			cs.setString(25, "");//V_ZERO_12 
			cs.setString(26, "");//V_ZERO_13 
			cs.setString(27, "");//V_ZERO_14 
			cs.setString(28, "");//V_ZERO_15 
			cs.setString(29, "");//V_ZERO_16 
			cs.setString(30, "");//V_VAT_1 
			cs.setString(31, "");//V_VAT_2 
			cs.setString(32, "");//V_VAT_3 
			cs.setString(33, "");//V_VAT_4 
			cs.setString(34, "");//V_VAT_5 
			cs.setString(35, "");//V_VAT_6 
			cs.setString(36, "");//V_VAT_7 
			cs.setString(37, "");//V_VAT_8 
			cs.setString(38, "");//V_VAT_9 
			cs.setString(39, "");//V_ETC 
			cs.setString(40, "");//V_TAX_AMT
			cs.setString(41, "");//V_TEMP1
			cs.setString(42, "");//V_TEMP2
			cs.setString(43, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(44);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("ERP_GL_NO", rs.getString("ERP_GL_NO"));
				subObject.put("TOT_AMT", rs.getString("TOT_AMT"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
				subObject.put("ZERO_1", rs.getString("ZERO_1"));
				subObject.put("ZERO_1_LOC", rs.getString("ZERO_1_LOC"));
				subObject.put("ZERO_2", rs.getString("ZERO_2"));
				subObject.put("ZERO_2_LOC", rs.getString("ZERO_2_LOC"));
				subObject.put("ZERO_3", rs.getString("ZERO_3"));
				subObject.put("ZERO_3_LOC", rs.getString("ZERO_3_LOC"));
				subObject.put("ZERO_4", rs.getString("ZERO_4"));
				subObject.put("ZERO_5", rs.getString("ZERO_5"));
				subObject.put("ZERO_6", rs.getString("ZERO_6"));
				subObject.put("ZERO_6_LOC", rs.getString("ZERO_6_LOC"));
				subObject.put("ZERO_7", rs.getString("ZERO_7"));
				subObject.put("ZERO_8_LOC", rs.getString("ZERO_8_LOC"));
				subObject.put("ZERO_8", rs.getString("ZERO_8"));
				subObject.put("ZERO_9", rs.getString("ZERO_9"));
				subObject.put("ZERO_9_LOC", rs.getString("ZERO_9_LOC"));
				subObject.put("ZERO_10", rs.getString("ZERO_10"));
				subObject.put("ZERO_10_LOC", rs.getString("ZERO_10_LOC"));
				subObject.put("ZERO_11", rs.getString("ZERO_11"));
				subObject.put("ZERO_11_LOC", rs.getString("ZERO_11_LOC"));
				subObject.put("ZERO_12", rs.getString("ZERO_12"));
				subObject.put("ZERO_12_LOC", rs.getString("ZERO_12_LOC"));
				subObject.put("ZERO_13", rs.getString("ZERO_13"));
				subObject.put("ZERO_13_LOC", rs.getString("ZERO_13_LOC"));
				subObject.put("ZERO_14", rs.getString("ZERO_14"));
				subObject.put("ZERO_14_LOC", rs.getString("ZERO_14_LOC"));
				subObject.put("ZERO_15", rs.getString("ZERO_15"));
				subObject.put("ZERO_15_LOC", rs.getString("ZERO_15_LOC"));
				subObject.put("ZERO_16", rs.getString("ZERO_16"));
				subObject.put("ZERO_16_LOC", rs.getString("ZERO_16_LOC"));
				subObject.put("VAT_1", rs.getString("VAT_1"));
				subObject.put("VAT_2", rs.getString("VAT_2"));
				subObject.put("VAT_3", rs.getString("VAT_3"));
				subObject.put("VAT_4", rs.getString("VAT_4"));
				subObject.put("VAT_5", rs.getString("VAT_5"));
				subObject.put("VAT_6", rs.getString("VAT_6"));
				subObject.put("VAT_7", rs.getString("VAT_7"));
				subObject.put("VAT_8", rs.getString("VAT_8"));
				subObject.put("VAT_9", rs.getString("VAT_9"));
				subObject.put("ETC", rs.getString("ETC"));
				subObject.put("TAX_AMT", rs.getString("TAX_AMT"));
				subObject.put("LINE_CD", rs.getString("LINE_CD"));
				subObject.put("TRANS_TYPE_NM", rs.getString("TRANS_TYPE_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("TOT_WITHOUT_VAT", rs.getString("TOT_WITHOUT_VAT"));
				
				subObject.put("OCEANAIR_RATE",rs.getString("OCEANAIR_RATE"));
				subObject.put("BAF_RATE",rs.getString("BAF_RATE"));
				subObject.put("LSS_RATE",rs.getString("LSS_RATE"));
				subObject.put("THCCGC_RATE",rs.getString("THCCGC_RATE"));
				subObject.put("DOCUM_RATE",rs.getString("DOCUM_RATE"));
				subObject.put("AMEND_RATE",rs.getString("AMEND_RATE"));
				subObject.put("SEAL_RATE",rs.getString("SEAL_RATE"));
				subObject.put("AMS_RATE",rs.getString("AMS_RATE"));
				subObject.put("CFS_AIR_RATE",rs.getString("CFS_AIR_RATE"));
				subObject.put("SHORING_RATE",rs.getString("SHORING_RATE"));
				subObject.put("HAND_RATE",rs.getString("HAND_RATE"));
				subObject.put("STORAGE_RATE",rs.getString("STORAGE_RATE"));
				subObject.put("SHUTTLE_RATE",rs.getString("SHUTTLE_RATE"));
				subObject.put("TRUCK_RATE",rs.getString("TRUCK_RATE"));
				subObject.put("VGM_RATE",rs.getString("VGM_RATE"));
				subObject.put("AIR_RATE",rs.getString("AIR_RATE"));
				subObject.put("FUMIGATION_RATE",rs.getString("FUMIGATION_RATE"));
				subObject.put("DESTTRUCK_RATE",rs.getString("DESTTRUCK_RATE"));
				subObject.put("TRANSMISSION_RATE",rs.getString("TRANSMISSION_RATE"));
				subObject.put("BL_RATE",rs.getString("BL_RATE"));
				subObject.put("CUSTOMSC_RATE",rs.getString("CUSTOMSC_RATE"));
				subObject.put("ISPS_RATE",rs.getString("ISPS_RATE"));
				subObject.put("DEST_THC_RATE",rs.getString("DEST_THC_RATE"));
				subObject.put("CLEAN_RATE",rs.getString("CLEAN_RATE"));
				subObject.put("OTC_RATE",rs.getString("OTC_RATE"));
				subObject.put("WHF_RATE",rs.getString("WHF_RATE"));
				
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T4S") || V_TYPE.equals("T4S_N")) {
			cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(6, "");//V_S_BP_NM 
			cs.setString(7, V_CFM_DT);//V_CFM_DT 
			cs.setString(8, "");//V_CFM_DT_TO 
			cs.setString(9, "");//V_TEMP_GL_NO 
			cs.setString(10, "");//V_PRM_RATES
			cs.setString(11, "");//V_PRM_AMT 
			cs.setString(12, "");//V_TOT_AMT 
			cs.setString(13, "");//V_XCHG_RT 
			cs.setString(14, "");//V_ZERO_1 
			cs.setString(15, "");//V_ZERO_2 
			cs.setString(16, "");//V_ZERO_3 
			cs.setString(17, "");//V_ZERO_4 
			cs.setString(18, "");//V_ZERO_5 
			cs.setString(19, "");//V_ZERO_6 
			cs.setString(20, "");//V_ZERO_7 
			cs.setString(21, "");//V_ZERO_8 
			cs.setString(22, "");//V_ZERO_9 
			cs.setString(23, "");//V_ZERO_10 
			cs.setString(24, "");//V_ZERO_11 
			cs.setString(25, "");//V_ZERO_12 
			cs.setString(26, "");//V_ZERO_13 
			cs.setString(27, "");//V_ZERO_14 
			cs.setString(28, "");//V_ZERO_15 
			cs.setString(29, "");//V_ZERO_16 
			cs.setString(30, "");//V_VAT_1 
			cs.setString(31, "");//V_VAT_2 
			cs.setString(32, "");//V_VAT_3 
			cs.setString(33, "");//V_VAT_4 
			cs.setString(34, "");//V_VAT_5 
			cs.setString(35, "");//V_VAT_6 
			cs.setString(36, "");//V_VAT_7 
			cs.setString(37, "");//V_VAT_8 
			cs.setString(38, "");//V_VAT_9 
			cs.setString(39, "");//V_ETC 
			cs.setString(40, "");//V_TAX_AMT
			cs.setString(41, "");//V_TEMP1
			cs.setString(42, "");//V_TEMP2
			cs.setString(43, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(44);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("ERP_GL_NO", rs.getString("ERP_GL_NO"));
				subObject.put("TOT_AMT", rs.getString("TOT_AMT"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
				subObject.put("ZERO_1", rs.getString("ZERO_1"));
				subObject.put("ZERO_1_LOC", rs.getString("ZERO_1_LOC"));
				subObject.put("ZERO_2", rs.getString("ZERO_2"));
				subObject.put("ZERO_2_LOC", rs.getString("ZERO_2_LOC"));
				subObject.put("ZERO_3", rs.getString("ZERO_3"));
				subObject.put("ZERO_3_LOC", rs.getString("ZERO_3_LOC"));
				subObject.put("ZERO_4", rs.getString("ZERO_4"));
				subObject.put("ZERO_5", rs.getString("ZERO_5"));
				subObject.put("ZERO_6", rs.getString("ZERO_6"));
				subObject.put("ZERO_6_LOC", rs.getString("ZERO_6_LOC"));
				subObject.put("ZERO_7", rs.getString("ZERO_7"));
				subObject.put("ETC", rs.getString("ETC"));
				subObject.put("LINE_CD", rs.getString("LINE_CD"));
				subObject.put("TRANS_TYPE_NM", rs.getString("TRANS_TYPE_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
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
			cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(6, V_YYYYMM);//V_YYYYMM 
			cs.setString(7, V_CFM_DT);//V_CFM_DT 
			cs.setString(8, V_BL_DOC_NO);//V_CFM_DT_TO 
			cs.setString(9, "");//V_TEMP_GL_NO 
			cs.setString(10, "");//V_PRM_RATES
			cs.setString(11, "");//V_PRM_AMT 
			cs.setString(12, "");//V_TOT_AMT 
			cs.setString(13, "");//V_XCHG_RT 
			cs.setString(14, "");//V_ZERO_1 
			cs.setString(15, "");//V_ZERO_2 
			cs.setString(16, "");//V_ZERO_3 
			cs.setString(17, "");//V_ZERO_4 
			cs.setString(18, "");//V_ZERO_5 
			cs.setString(19, "");//V_ZERO_6 
			cs.setString(20, "");//V_ZERO_7 
			cs.setString(21, "");//V_ZERO_8 
			cs.setString(22, "");//V_ZERO_9 
			cs.setString(23, "");//V_ZERO_10 
			cs.setString(24, "");//V_ZERO_11 
			cs.setString(25, "");//V_ZERO_12 
			cs.setString(26, "");//V_ZERO_13 
			cs.setString(27, "");//V_ZERO_14 
			cs.setString(28, "");//V_ZERO_15 
			cs.setString(29, "");//V_ZERO_16 
			cs.setString(30, "");//V_VAT_1 
			cs.setString(31, "");//V_VAT_2 
			cs.setString(32, "");//V_VAT_3 
			cs.setString(33, "");//V_VAT_4 
			cs.setString(34, "");//V_VAT_5 
			cs.setString(35, "");//V_VAT_6 
			cs.setString(36, "");//V_VAT_7 
			cs.setString(37, "");//V_VAT_8 
			cs.setString(38, "");//V_VAT_9 
			cs.setString(39, "");//V_ETC 
			cs.setString(40, "");//V_TAX_AMT
			cs.setString(41, "");//V_TEMP1
			cs.setString(42, "");//V_TEMP2
			cs.setString(43, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(44);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("TRANS_TYPE_NM", rs.getString("TRANS_TYPE_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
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
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					String V_ETD = hashMap.get("ETD") == null ? "" : hashMap.get("ETD").toString().toUpperCase().substring(0, 10);
					String V_TOT_AMT = hashMap.get("TOT_AMT") == null ? "" : hashMap.get("TOT_AMT").toString();
					String V_XCHG_RT = hashMap.get("XCHG_RT") == null ? "" : hashMap.get("XCHG_RT").toString();
					String V_ETC = hashMap.get("ETC") == null ? "" : hashMap.get("ETC").toString();
					String V_TAX_AMT = hashMap.get("TAX_AMT") == null ? "" : hashMap.get("TAX_AMT").toString();
					String V_VAT_1 = hashMap.get("VAT_1") == null ? "" : hashMap.get("VAT_1").toString();
					String V_VAT_2 = hashMap.get("VAT_2") == null ? "" : hashMap.get("VAT_2").toString();
					String V_VAT_3 = hashMap.get("VAT_3") == null ? "" : hashMap.get("VAT_3").toString();
					String V_VAT_4 = hashMap.get("VAT_4") == null ? "" : hashMap.get("VAT_4").toString();
					String V_VAT_5 = hashMap.get("VAT_5") == null ? "" : hashMap.get("VAT_5").toString();
					String V_VAT_6 = hashMap.get("VAT_6") == null ? "" : hashMap.get("VAT_6").toString();
					String V_VAT_7 = hashMap.get("VAT_7") == null ? "" : hashMap.get("VAT_7").toString();
					String V_VAT_8 = hashMap.get("VAT_8") == null ? "" : hashMap.get("VAT_8").toString();
					String V_VAT_9 = hashMap.get("VAT_9") == null ? "" : hashMap.get("VAT_9").toString();
					String V_ZERO_1 = hashMap.get("ZERO_1") == null ? "" : hashMap.get("ZERO_1").toString();
					String V_ZERO_2 = hashMap.get("ZERO_2") == null ? "" : hashMap.get("ZERO_2").toString();
					String V_ZERO_3 = hashMap.get("ZERO_3") == null ? "" : hashMap.get("ZERO_3").toString();
					String V_ZERO_4 = hashMap.get("ZERO_4") == null ? "" : hashMap.get("ZERO_4").toString();
					String V_ZERO_5 = hashMap.get("ZERO_5") == null ? "" : hashMap.get("ZERO_5").toString();
					String V_ZERO_6 = hashMap.get("ZERO_6") == null ? "" : hashMap.get("ZERO_6").toString();
					String V_ZERO_7 = hashMap.get("ZERO_7") == null ? "" : hashMap.get("ZERO_7").toString();
					String V_ZERO_8 = hashMap.get("ZERO_8") == null ? "" : hashMap.get("ZERO_8").toString();
					String V_ZERO_9 = hashMap.get("ZERO_9") == null ? "" : hashMap.get("ZERO_9").toString();
					String V_ZERO_10 = hashMap.get("ZERO_10") == null ? "" : hashMap.get("ZERO_10").toString();
					String V_ZERO_11 = hashMap.get("ZERO_11") == null ? "" : hashMap.get("ZERO_11").toString();
					String V_ZERO_12 = hashMap.get("ZERO_12") == null ? "" : hashMap.get("ZERO_12").toString();
					String V_ZERO_13 = hashMap.get("ZERO_13") == null ? "" : hashMap.get("ZERO_13").toString();
					String V_ZERO_14 = hashMap.get("ZERO_14") == null ? "" : hashMap.get("ZERO_14").toString();
					String V_ZERO_15 = hashMap.get("ZERO_15") == null ? "" : hashMap.get("ZERO_15").toString();
					String V_ZERO_16 = hashMap.get("ZERO_16") == null ? "" : hashMap.get("ZERO_16").toString();
					String V_INS_REMARK = hashMap.get("INS_REMARK") == null ? "" : hashMap.get("INS_REMARK").toString();

					cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE 
					cs.setString(2, V_COMP_ID);//V_COMP_ID 
					cs.setString(3, V_INV_NO);//V_INV_NO 
					cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
					cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
					cs.setString(6, "");//V_S_BP_NM 
					cs.setString(7, V_CFM_DT);//V_CFM_DT 
					cs.setString(8, "");//V_CFM_DT_TO 
					cs.setString(9, "");//V_TEMP_GL_NO 
					cs.setString(10, "");//V_PRM_RATES
					cs.setString(11, "");//V_PRM_AMT 
					cs.setString(12, V_TOT_AMT);//V_TOT_AMT
					cs.setString(13, V_XCHG_RT);//V_XCHG_RT
					cs.setString(14, V_ZERO_1);//V_ZERO_1 
					cs.setString(15, V_ZERO_2);//V_ZERO_2 
					cs.setString(16, V_ZERO_3);//V_ZERO_3 
					cs.setString(17, V_ZERO_4);//V_ZERO_4 
					cs.setString(18, V_ZERO_5);//V_ZERO_5 
					cs.setString(19, V_ZERO_6);//V_ZERO_6 
					cs.setString(20, V_ZERO_7);//V_ZERO_7 
					cs.setString(21, V_ZERO_8);//V_ZERO_8 
					cs.setString(22, V_ZERO_9);//V_ZERO_9 
					cs.setString(23, V_ZERO_10);//V_ZERO_10 
					cs.setString(24, V_ZERO_11);//V_ZERO_11 
					cs.setString(25, V_ZERO_12);//V_ZERO_12 
					cs.setString(26, V_ZERO_13);//V_ZERO_13 
					cs.setString(27, V_ZERO_14);//V_ZERO_14 
					cs.setString(28, V_ZERO_15);//V_ZERO_15 
					cs.setString(29, V_ZERO_16);//V_ZERO_16 
					cs.setString(30, V_VAT_1);//V_VAT_1 
					cs.setString(31, V_VAT_2);//V_VAT_2 
					cs.setString(32, V_VAT_3);//V_VAT_3 
					cs.setString(33, V_VAT_4);//V_VAT_4 
					cs.setString(34, V_VAT_5);//V_VAT_5 
					cs.setString(35, V_VAT_6);//V_VAT_6 
					cs.setString(36, V_VAT_7);//V_VAT_7 
					cs.setString(37, V_VAT_8);//V_VAT_8 
					cs.setString(38, V_VAT_9);//V_VAT_9 
					cs.setString(39, V_ETC);//V_ETC 
					cs.setString(40, V_TAX_AMT);//V_TAX_AMT
					cs.setString(41, V_INS_REMARK);//V_INS_REMARK
					cs.setString(42, V_ETD);//V_ETD
					cs.setString(43, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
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
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				String V_ETD = jsondata.get("ETD") == null ? "" : jsondata.get("ETD").toString().toUpperCase().substring(0, 10);
				String V_TOT_AMT = jsondata.get("TOT_AMT") == null ? "" : jsondata.get("TOT_AMT").toString();
				String V_XCHG_RT = jsondata.get("XCHG_RT") == null ? "" : jsondata.get("XCHG_RT").toString();
				String V_ETC = jsondata.get("ETC") == null ? "" : jsondata.get("ETC").toString();
				String V_TAX_AMT = jsondata.get("TAX_AMT") == null ? "" : jsondata.get("TAX_AMT").toString();
				String V_VAT_1 = jsondata.get("VAT_1") == null ? "" : jsondata.get("VAT_1").toString();
				String V_VAT_2 = jsondata.get("VAT_2") == null ? "" : jsondata.get("VAT_2").toString();
				String V_VAT_3 = jsondata.get("VAT_3") == null ? "" : jsondata.get("VAT_3").toString();
				String V_VAT_4 = jsondata.get("VAT_4") == null ? "" : jsondata.get("VAT_4").toString();
				String V_VAT_5 = jsondata.get("VAT_5") == null ? "" : jsondata.get("VAT_5").toString();
				String V_VAT_6 = jsondata.get("VAT_6") == null ? "" : jsondata.get("VAT_6").toString();
				String V_VAT_7 = jsondata.get("VAT_7") == null ? "" : jsondata.get("VAT_7").toString();
				String V_VAT_8 = jsondata.get("VAT_8") == null ? "" : jsondata.get("VAT_8").toString();
				String V_VAT_9 = jsondata.get("VAT_9") == null ? "" : jsondata.get("VAT_9").toString();
				String V_ZERO_1 = jsondata.get("ZERO_1") == null ? "" : jsondata.get("ZERO_1").toString();
				String V_ZERO_2 = jsondata.get("ZERO_2") == null ? "" : jsondata.get("ZERO_2").toString();
				String V_ZERO_3 = jsondata.get("ZERO_3") == null ? "" : jsondata.get("ZERO_3").toString();
				String V_ZERO_4 = jsondata.get("ZERO_4") == null ? "" : jsondata.get("ZERO_4").toString();
				String V_ZERO_5 = jsondata.get("ZERO_5") == null ? "" : jsondata.get("ZERO_5").toString();
				String V_ZERO_6 = jsondata.get("ZERO_6") == null ? "" : jsondata.get("ZERO_6").toString();
				String V_ZERO_7 = jsondata.get("ZERO_7") == null ? "" : jsondata.get("ZERO_7").toString();
				String V_ZERO_8 = jsondata.get("ZERO_8") == null ? "" : jsondata.get("ZERO_8").toString();
				String V_ZERO_9 = jsondata.get("ZERO_9") == null ? "" : jsondata.get("ZERO_9").toString();
				String V_ZERO_10 = jsondata.get("ZERO_10") == null ? "" : jsondata.get("ZERO_10").toString();
				String V_ZERO_11 = jsondata.get("ZERO_11") == null ? "" : jsondata.get("ZERO_11").toString();
				String V_ZERO_12 = jsondata.get("ZERO_12") == null ? "" : jsondata.get("ZERO_12").toString();
				String V_ZERO_13 = jsondata.get("ZERO_13") == null ? "" : jsondata.get("ZERO_13").toString();
				String V_ZERO_14 = jsondata.get("ZERO_14") == null ? "" : jsondata.get("ZERO_14").toString();
				String V_ZERO_15 = jsondata.get("ZERO_15") == null ? "" : jsondata.get("ZERO_15").toString();
				String V_ZERO_16 = jsondata.get("ZERO_16") == null ? "" : jsondata.get("ZERO_16").toString();
				String V_INS_REMARK = jsondata.get("INS_REMARK") == null ? "" : jsondata.get("INS_REMARK").toString();

				cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE 
				cs.setString(2, V_COMP_ID);//V_COMP_ID 
				cs.setString(3, V_INV_NO);//V_INV_NO 
				cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
				cs.setString(5, V_S_BP_CD);//V_S_BP_CD 
				cs.setString(6, "");//V_S_BP_NM 
				cs.setString(7, V_CFM_DT);//V_CFM_DT 
				cs.setString(8, "");//V_CFM_DT_TO 
				cs.setString(9, "");//V_TEMP_GL_NO 
				cs.setString(10, "");//V_PRM_RATES
				cs.setString(11, "");//V_PRM_AMT 
				cs.setString(12, V_TOT_AMT);//V_TOT_AMT
				cs.setString(13, V_XCHG_RT);//V_XCHG_RT
				cs.setString(14, V_ZERO_1);//V_ZERO_1 
				cs.setString(15, V_ZERO_2);//V_ZERO_2 
				cs.setString(16, V_ZERO_3);//V_ZERO_3 
				cs.setString(17, V_ZERO_4);//V_ZERO_4 
				cs.setString(18, V_ZERO_5);//V_ZERO_5 
				cs.setString(19, V_ZERO_6);//V_ZERO_6 
				cs.setString(20, V_ZERO_7);//V_ZERO_7 
				cs.setString(21, V_ZERO_8);//V_ZERO_8 
				cs.setString(22, V_ZERO_9);//V_ZERO_9 
				cs.setString(23, V_ZERO_10);//V_ZERO_10 
				cs.setString(24, V_ZERO_11);//V_ZERO_11 
				cs.setString(25, V_ZERO_12);//V_ZERO_12 
				cs.setString(26, V_ZERO_13);//V_ZERO_13 
				cs.setString(27, V_ZERO_14);//V_ZERO_14 
				cs.setString(28, V_ZERO_15);//V_ZERO_15 
				cs.setString(29, V_ZERO_16);//V_ZERO_16 
				cs.setString(30, V_VAT_1);//V_VAT_1 
				cs.setString(31, V_VAT_2);//V_VAT_2 
				cs.setString(32, V_VAT_3);//V_VAT_3 
				cs.setString(33, V_VAT_4);//V_VAT_4 
				cs.setString(34, V_VAT_5);//V_VAT_5 
				cs.setString(35, V_VAT_6);//V_VAT_6 
				cs.setString(36, V_VAT_7);//V_VAT_7 
				cs.setString(37, V_VAT_8);//V_VAT_8 
				cs.setString(38, V_VAT_9);//V_VAT_9 
				cs.setString(39, V_ETC);//V_ETC 
				cs.setString(40, V_TAX_AMT);//V_TAX_AMT
				cs.setString(41, V_INS_REMARK);//V_INS_REMARK
				cs.setString(42, V_ETD);//V_ETD
				cs.setString(43, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			}
			
		} 
		else if (V_TYPE.equals("IF")) {
			cs = conn.prepareCall("call USP_003_A_TEMP_INV_FR_TOT(?,?,?,?,?,?,?,?,?,?)");

			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_INV_NO);//V_INV_NO
			cs.setString(4, "");//V_TEMP_GL_NO
			cs.setString(5, V_BP_TYPE);//V_BP_TYPE
			cs.setString(6, "");//V_LINE_CD
			cs.setString(7, V_YYYYMM);//V_TEMP_GL_DT
			cs.setString(8, V_PAY_PLAN_DT);//V_PAY_PLAN_DT 결재예정일
			cs.setString(9, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(10);
	
			V_TEMP_GL_NO = "";
			V_TEMP_GL_DT = "";
			
			if (rs.next()) {
				V_TEMP_GL_NO = rs.getString("V_TEMP_GL_NO");
				V_TEMP_GL_DT = rs.getString("V_TEMP_GL_DT");
			}
			
			jsonObject.put("TEMP_GL_NO", V_TEMP_GL_NO);
			jsonObject.put("TEMP_GL_DT", V_TEMP_GL_DT);
	
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} /* else if (V_TYPE.equals("IU")) {
			
			String strSql = "";
			strSql += " INSERT INTO S_INV_TEMP_TG_HSPF ";
			strSql += " SELECT COMP_ID,'" + V_TEMP_GL_NO + "' ";
			strSql += " , '" + V_BP_TYPE + "', INV_NO ";
			strSql += " , '" + V_TEMP_GL_DT + "' ";
			strSql += " , '" + V_USR_ID + "', SYSDATE ";
			strSql += " , '" + V_USR_ID + "', SYSDATE ";
			strSql += " , CASE WHEN DOC_TYPE = 'A' THEN 'A109' ";
			strSql += " WHEN DOC_TYPE = 'B' THEN 'A110' ";
			strSql += " ELSE ( ";
			strSql += " CASE WHEN S_BP_CD IN ('00296','04529','08641') THEN 'A110' ";
			strSql += " WHEN S_BP_CD IN ('03260','00923','04247','04858','04224') THEN 'A109' ";
			strSql += " WHEN S_BP_CD = '04716' THEN (CASE WHEN S_BP_SEQ = 1 THEN 'A109' ELSE 'A110' END) ";
			strSql += " ELSE '' END ";
			strSql += " ) END LINE_CD, '' ";
			strSql += " FROM S_INV_PT_HDR_TOT_HSPF ";
			strSql += " WHERE  COMP_ID ='" + V_COMP_ID + "' ";
			strSql += " AND    INV_NO IN (" + V_INV_NO + ") ";
			
			stmt.executeQuery(strSql);
	
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close();
			
		} */ else if (V_TYPE.equals("I") || V_TYPE.equals("D")) {
			
			if (V_TYPE.equals("I")) {
				
				String strSql = "";
				
				strSql += " DELETE FROM S_INV_TEMP_TG_HSPF ";
				strSql += " WHERE  COMP_ID ='" + V_COMP_ID + "' ";
				strSql += " AND    INV_NO IN (" + V_INV_NO + ") ";
				strSql += " AND    BP_TYPE ='" + V_BP_TYPE + "' ";
				strSql += " AND    TEMP_GL_DT ='" + V_TEMP_GL_DT + "' ";

				stmt.executeQuery(strSql);
				
				strSql = "";
				strSql += " INSERT INTO S_INV_TEMP_TG_HSPF ";
				strSql += " ( COMP_ID, TEMP_GL_NO, BP_TYPE, INV_NO, TEMP_GL_DT ";
				strSql += " , INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT, LINE_CD ) ";//ERP_GL_NO 는 프로시저 [ERP-IF-6] 에서 UPDATE
				strSql += " SELECT COMP_ID,'" + V_TEMP_GL_NO + "' ";
				strSql += " , '" + V_BP_TYPE + "', INV_NO ";
				strSql += " , '" + V_TEMP_GL_DT + "' ";
				strSql += " , '" + V_USR_ID + "', SYSDATE ";
				strSql += " , '" + V_USR_ID + "', SYSDATE ";
				strSql += " , CASE WHEN DOC_TYPE = 'A' THEN 'A109' ";
				strSql += " WHEN DOC_TYPE = 'B' THEN 'A110' ";
				strSql += " ELSE ( ";
				strSql += " CASE WHEN S_BP_CD IN ('00296','04529','08641') THEN 'A110' ";
				strSql += " WHEN S_BP_CD IN ('03260','00923','04247','04858','04224') THEN 'A109' ";
				strSql += " WHEN S_BP_CD = '04716' THEN (CASE WHEN S_BP_SEQ = 1 THEN 'A109' ELSE 'A110' END) ";
				strSql += " ELSE 'A109' END ";
				strSql += " ) END LINE_CD ";
				strSql += " FROM S_INV_PT_HDR_TOT_HSPF ";
				strSql += " WHERE  COMP_ID ='" + V_COMP_ID + "' ";
				strSql += " AND    INV_NO IN (" + V_INV_NO + ") ";

				stmt.executeQuery(strSql);
			}

			cs = conn.prepareCall("call USP_003_A_TEMP_INV_FR_TOT(?,?,?,?,?,?,?,?,?,?)");

			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_INV_NO
			cs.setString(4, V_TEMP_GL_NO);//V_TEMP_GL_NO
			cs.setString(5, V_BP_TYPE);//V_BP_TYPE
			cs.setString(6, V_DEPT_CD);//V_DEPT_CD
			cs.setString(7, V_TEMP_GL_DT);//V_TEMP_GL_DT
			cs.setString(8, V_PAY_PLAN_DT);//V_PAY_PLAN_DT 결재예정일
			cs.setString(9, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(10);
			
			String emp_no = "";

			while (rs.next()) {
				if (rs.getString("FILE_IN_SYSTEM_NM") != null && !rs.getString("FILE_IN_SYSTEM_NM").equals("") && V_BP_TYPE.equals("B")) {
				String file_nm = rs.getString("FILE_NAME");
				String file_in_system_nm = rs.getString("FILE_IN_SYSTEM_NM");
				V_TEMP_GL_NO = rs.getString("TEMP_GL_NO");
				emp_no = rs.getString("EMP_NO");
				
				int pos = file_in_system_nm.lastIndexOf(".");
				String ext = file_in_system_nm.substring(pos+1);
				
				Path path = Paths.get("/data/S_BL_DOC/" + file_in_system_nm);
				//Path path = Paths.get("D:\\TEST\\" + file_in_system_nm);
				boolean pathExists = Files.exists(path, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
				
				if(pathExists == true) {
					String bytes = Long.toString(Files.size(path));
			    	Path filePathToMove = Paths.get("/data/ELEC/" + file_in_system_nm);
			    	//Path filePathToMove = Paths.get("D:\\TEST2\\" + file_in_system_nm);
			    	
			    	if(V_TYPE.equals("I")) { //확정
			    		Files.deleteIfExists(filePathToMove);
			    		Files.copy(path, filePathToMove);
	 				} else if(V_TYPE.equals("D")) { //확정취소
	 					Files.deleteIfExists(filePathToMove);
	 				}
					
					e_cs = e_conn.prepareCall("{call USP_S_BL_TG_FILE_UPLOAD_ERP(?,?,?,?,?,?,?)}");
					e_cs.setString(1, V_TYPE);
					e_cs.setString(2, V_TEMP_GL_NO);
					e_cs.setString(3, file_nm);
					e_cs.setString(4, file_in_system_nm);
					e_cs.setString(5, ext);
					e_cs.setString(6, bytes);
					e_cs.setString(7, V_USR_ID);
					e_cs.execute();
			    }
				} else {
					V_TEMP_GL_NO = rs.getString("TEMP_GL_NO");
					emp_no = rs.getString("EMP_NO");
				}
			}

			if (V_TEMP_GL_NO.contains("TG")) {
				/*애니링크 시작*/
 				JSONObject anyObject = new JSONObject();
 				JSONArray anyArray = new JSONArray();
 				JSONObject anySubObject = new JSONObject();

 				URL url = null;
				
 				if(V_TYPE.equals("I")) { //확정
 					url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_insert"); 
 				} else if(V_TYPE.equals("D")) { //확정취소
 					url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_cancel"); 
 				}
				
 				URLConnection con = url.openConnection();
 				con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
 				con.setDoOutput(true);

 				anySubObject.put("V_TEMP_GL_NO", V_TEMP_GL_NO);
 				anySubObject.put("V_USR_ID", emp_no);
 				anySubObject.put("V_DB_ID", "sa");
 				anySubObject.put("V_DB_PW", "hsnadmin");

 				anyArray.add(anySubObject);
 				anyObject.put("data", anyArray);
 				String parameter = anyObject + "";

 				OutputStreamWriter wr = new OutputStreamWriter(con.getOutputStream());
 				wr.write(parameter);
 				wr.flush();

 				BufferedReader rd = null;

 				rd = new BufferedReader(new InputStreamReader(con.getInputStream(), "UTF-8"));
 				String line = null;
 				String result = null;
 				while ((line = rd.readLine()) != null) {
 					result = URLDecoder.decode(line, "UTF-8");
 				}
				
 				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
 				pw.print(result);
 				pw.flush();
 				pw.close();
 			}
		
		} else if (V_TYPE.equals("SYNC2")) {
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
					String V_LINE_CD = hashMap.get("LINE_CD") == null ? "" : hashMap.get("LINE_CD").toString();

					cs = conn.prepareCall("call USP_003_A_TEMP_INV_FR_TOT(?,?,?,?,?,?,?,?,?,?)");

					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_INV_NO);//V_INV_NO
					cs.setString(4, V_TEMP_GL_NO);//V_TEMP_GL_NO
					cs.setString(5, V_BP_TYPE);//V_BP_TYPE
					cs.setString(6, V_LINE_CD);//V_LINE_CD
					cs.setString(7, V_TEMP_GL_DT);//V_TEMP_GL_DT
					cs.setString(8, V_PAY_PLAN_DT);//V_PAY_PLAN_DT 결재예정일
					cs.setString(9, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}

			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_INV_NO = jsondata.get("INV_NO") == null ? "" : jsondata.get("INV_NO").toString();
				String V_LINE_CD = jsondata.get("LINE_CD") == null ? "" : jsondata.get("LINE_CD").toString();

				cs = conn.prepareCall("call USP_003_A_TEMP_INV_FR_TOT(?,?,?,?,?,?,?,?,?,?)");

				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_INV_NO);//V_INV_NO
				cs.setString(4, V_TEMP_GL_NO);//V_TEMP_GL_NO
				cs.setString(5, V_BP_TYPE);//V_BP_TYPE
				cs.setString(6, V_LINE_CD);//V_LINE_CD
				cs.setString(7, V_TEMP_GL_DT);//V_TEMP_GL_DT
				cs.setString(8, V_PAY_PLAN_DT);//V_PAY_PLAN_DT 결재예정일
				cs.setString(9, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
			
			/* response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close(); */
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
		//MSSQL
		if (e_cs != null) try {
			e_cs.close();
		} catch (SQLException ex) {}
		if (e_rs != null) try {
			e_rs.close();
		} catch (SQLException ex) {}
		if (e_stmt != null) try {
			e_stmt.close();
		} catch (SQLException ex) {}
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>


