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
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null || request.getParameter("V_YYYYMM").equals("") ? "" : request.getParameter("V_YYYYMM").toString().replaceAll("-","").substring(0, 6);

		if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, "");//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(35);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BF_S_PRC", rs.getString("BF_S_PRC"));
				subObject.put("S_PRC", rs.getString("S_PRC"));
				subObject.put("DIF_PRC", rs.getString("DIF_PRC"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("S_PRC1", rs.getString("S_PRC1"));
				subObject.put("DIF_PRC1", rs.getString("DIF_PRC1"));
				subObject.put("S_PRC2", rs.getString("S_PRC2"));
				subObject.put("DIF_PRC2", rs.getString("DIF_PRC2"));
				subObject.put("APLY_DT", rs.getString("APLY_DT"));
				subObject.put("APLY_DT1", rs.getString("APLY_DT1"));
				subObject.put("APLY_DT2", rs.getString("APLY_DT2"));
				subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));
				subObject.put("CHG_DT", rs.getString("CHG_DT"));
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

		} else if (V_TYPE.equals("MAIL_S")) {

			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, "");//V_S_BP_NM
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, "");//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(35);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BF_S_PRC", rs.getString("BF_S_PRC"));
				subObject.put("S_PRC", rs.getString("S_PRC"));
				subObject.put("DIF_PRC", rs.getString("DIF_PRC"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("S_PRC1", rs.getString("S_PRC1"));
				subObject.put("DIF_PRC1", rs.getString("DIF_PRC1"));
				subObject.put("S_PRC2", rs.getString("S_PRC2"));
				subObject.put("DIF_PRC2", rs.getString("DIF_PRC2"));
				subObject.put("APLY_DT", rs.getString("APLY_DT"));
				subObject.put("APLY_DT1", rs.getString("APLY_DT1"));
				subObject.put("APLY_DT2", rs.getString("APLY_DT2"));
				subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));
				subObject.put("CHG_DT", rs.getString("CHG_DT"));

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

			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, "");//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(35);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));
				subObject.put("DD_PRC", rs.getString("DD_PRC"));
				subObject.put("DD_CUR", rs.getString("DD_CUR"));
				subObject.put("DD_DOC_PRC", rs.getString("DD_DOC_PRC"));
				subObject.put("DD_QTY", rs.getString("DD_QTY"));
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

		} else if (V_TYPE.equals("S3")) {

			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, "");//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(35);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S4")) {

			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, "");//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(35);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));
				subObject.put("DD_PRC", rs.getString("DD_PRC"));
				subObject.put("DD_CUR", rs.getString("DD_CUR"));
				subObject.put("DD_DOC_PRC", rs.getString("DD_DOC_PRC"));
				subObject.put("DD_QTY", rs.getString("DD_QTY"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("LOAD_DT", rs.getString("LOAD_DT"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("PACKING", rs.getString("PACKING"));
				subObject.put("CONT_DT", rs.getString("CONT_DT"));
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

		} else if (V_TYPE.equals("S5")) {

			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, "");//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(35);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				//subObject.put("MAIL_YN", rs.getString("MAIL_YN"));
				//subObject.put("MAIL_SEND_DT", rs.getString("MAIL_SEND_DT"));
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

		} else if (V_TYPE.equals("SBP")) {
			String sql = ""; 
			sql += " SELECT BP_NM S_BP_NM, BP_CD S_BP_CD "; 
			sql += " FROM B_BIZ_HSPF ";
			sql += " WHERE BIZ_TYPE IN ('C','T') ";
			//sql += " AND ORG_TYPE='O' ";
			sql += " AND COMP_ID = 'HSN' ";
			sql += " ORDER BY BP_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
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
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					String V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_BF_S_PRC = hashMap.get("BF_S_PRC") == null ? "" : hashMap.get("BF_S_PRC").toString();
					String V_S_PRC = hashMap.get("S_PRC") == null ? "" : hashMap.get("S_PRC").toString();
					String V_S_PRC1 = hashMap.get("S_PRC1") == null ? "" : hashMap.get("S_PRC1").toString();
					String V_S_PRC2 = hashMap.get("S_PRC2") == null ? "" : hashMap.get("S_PRC2").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					String V_PAY_METH = hashMap.get("PAY_METH") == null ? "" : hashMap.get("PAY_METH").toString();
					String V_IN_TERMS = hashMap.get("IN_TERMS") == null ? "" : hashMap.get("IN_TERMS").toString();
					String V_APLY_DT = hashMap.get("APLY_DT") == null ? "" : hashMap.get("APLY_DT").toString();
					String V_APLY_DT1 = hashMap.get("APLY_DT1") == null ? "" : hashMap.get("APLY_DT1").toString();
					String V_APLY_DT2 = hashMap.get("APLY_DT2") == null ? "" : hashMap.get("APLY_DT2").toString();
					String V_UNIT = hashMap.get("UNIT") == null ? "" : hashMap.get("UNIT").toString();
					String V_DD_PRC = hashMap.get("DD_PRC") == null ? "" : hashMap.get("DD_PRC").toString();
					String V_DD_QTY = hashMap.get("DD_QTY") == null ? "" : hashMap.get("DD_QTY").toString();
					String V_DD_DOC_PRC = hashMap.get("DD_DOC_PRC") == null ? "" : hashMap.get("DD_DOC_PRC").toString();
					String V_DD_CUR = hashMap.get("DD_CUR") == null ? "" : hashMap.get("DD_CUR").toString();
					String V_DD_REMARK = hashMap.get("DD_REMARK") == null ? "" : hashMap.get("DD_REMARK").toString();
					String V_CHG_DT = hashMap.get("CHG_DT") == null ? "" : hashMap.get("CHG_DT").toString().substring(0, 10);
					String V_CONT_DT = hashMap.get("CONT_DT") == null ? "" : hashMap.get("CONT_DT").toString().substring(0, 10);
					String V_MAKER = hashMap.get("MAKER") == null ? "" : hashMap.get("MAKER").toString();
					String V_LOAD_DT = hashMap.get("LOAD_DT") == null ? "" : hashMap.get("LOAD_DT").toString();
					String V_PACKING = hashMap.get("PACKING") == null ? "" : hashMap.get("PACKING").toString();
					
					if ((V_TYPE.equals("C") || V_TYPE.equals("D")) && i == 0) {
						cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID
						cs.setString(2, V_TYPE+"I");//V_TYPE
						cs.setString(3, "");//V_YYYYMM
						cs.setString(4, V_S_BP_CD);//V_S_BP_CD
						cs.setString(5, "");//V_S_BP_NM
						cs.setString(6, "");//V_ITEM_CD
						cs.setString(7, "");//V_ITEM_NM
						cs.setString(8, "");//V_S_PRC
						cs.setString(9, "");//V_REMARK
						cs.setString(10, "");//V_PAY_METH
						cs.setString(11, "");//V_IN_TERMS
						cs.setString(12, "");//V_CP_NO
						cs.setString(13, "");//V_BF_S_PRC
						cs.setString(14, "");//V_S_PRC1
						cs.setString(15, "");//V_S_PRC2
						cs.setString(16, "");//V_UNIT
						cs.setString(17, "");//V_APLY_DT
						cs.setString(18, "");//V_APLY_DT1
						cs.setString(19, "");//V_APLY_DT2
						cs.setString(20, "");//V_CHG_DT
						cs.setString(21, "");//V_DD_CUR
						cs.setString(22, "");//V_DD_PRC
						cs.setString(23, "");//V_DD_DOC_PRC
						cs.setString(24, "");//V_DD_QTY
						cs.setString(25, "");//V_PARAM1
						cs.setString(26, "");//V_PARAM2
						cs.setString(27, "");//V_MAKER
						cs.setString(28, "");//V_LOAD_DT
						cs.setString(29, "");//V_PACKING
						cs.setString(30, V_CONT_DT);//V_CONT_DT
						cs.setString(31, "");//V_PARAM2
						cs.setString(32, "");//V_PARAM3
						cs.setString(33, "");//V_PARAM4
						cs.setString(34, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(35);
						while (rs.next()) {
							V_CP_NO = rs.getString("CP_NO");
						}
					}
					
					cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_S_BP_CD);//V_S_BP_CD
					cs.setString(5, "");//V_S_BP_NM
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, V_S_PRC);//V_S_PRC
					cs.setString(9, V_REMARK);//V_REMARK
					cs.setString(10, V_PAY_METH);//V_PAY_METH
					cs.setString(11, V_IN_TERMS);//V_IN_TERMS
					cs.setString(12, V_CP_NO);//V_CP_NO
					cs.setString(13, V_BF_S_PRC);//V_BF_S_PRC
					cs.setString(14, V_S_PRC1);//V_S_PRC1
					cs.setString(15, V_S_PRC2);//V_S_PRC2
					cs.setString(16, V_UNIT);//V_UNIT
					cs.setString(17, V_APLY_DT);//V_APLY_DT
					cs.setString(18, V_APLY_DT1);//V_APLY_DT1
					cs.setString(19, V_APLY_DT2);//V_APLY_DT2
					cs.setString(20, V_CHG_DT);//V_CHG_DT
					cs.setString(21, V_DD_CUR);//V_DD_CUR
					cs.setString(22, V_DD_PRC);//V_DD_PRC
					cs.setString(23, V_DD_DOC_PRC);//V_DD_DOC_PRC
					cs.setString(24, V_DD_QTY);//V_DD_QTY
					cs.setString(25, V_DD_REMARK);//V_PARAM1
					cs.setString(26, "");//V_PARAM2
					cs.setString(27, V_MAKER);//V_MAKER
					cs.setString(28, V_LOAD_DT);//V_LOAD_DT
					cs.setString(29, V_PACKING);//V_PACKING
					cs.setString(30, V_CONT_DT);//V_CONT_DT
					cs.setString(31, "");//V_PARAM2
					cs.setString(32, "");//V_PARAM3
					cs.setString(33, "");//V_PARAM4
					cs.setString(34, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				String V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_BF_S_PRC = jsondata.get("BF_S_PRC") == null ? "" : jsondata.get("BF_S_PRC").toString();
				String V_S_PRC = jsondata.get("S_PRC") == null ? "" : jsondata.get("S_PRC").toString();
				String V_S_PRC1 = jsondata.get("S_PRC1") == null ? "" : jsondata.get("S_PRC1").toString();
				String V_S_PRC2 = jsondata.get("S_PRC2") == null ? "" : jsondata.get("S_PRC2").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				String V_PAY_METH = jsondata.get("PAY_METH") == null ? "" : jsondata.get("PAY_METH").toString();
				String V_IN_TERMS = jsondata.get("IN_TERMS") == null ? "" : jsondata.get("IN_TERMS").toString();
				String V_APLY_DT = jsondata.get("APLY_DT") == null ? "" : jsondata.get("APLY_DT").toString();
				String V_APLY_DT1 = jsondata.get("APLY_DT1") == null ? "" : jsondata.get("APLY_DT1").toString();
				String V_APLY_DT2 = jsondata.get("APLY_DT2") == null ? "" : jsondata.get("APLY_DT2").toString();
				String V_UNIT = jsondata.get("UNIT") == null ? "" : jsondata.get("UNIT").toString();
				String V_DD_PRC = jsondata.get("DD_PRC") == null ? "" : jsondata.get("DD_PRC").toString();
				String V_DD_QTY = jsondata.get("DD_QTY") == null ? "" : jsondata.get("DD_QTY").toString();
				String V_DD_DOC_PRC = jsondata.get("DD_DOC_PRC") == null ? "" : jsondata.get("DD_DOC_PRC").toString();
				String V_DD_CUR = jsondata.get("DD_CUR") == null ? "" : jsondata.get("DD_CUR").toString();
				String V_DD_REMARK = jsondata.get("DD_REMARK") == null ? "" : jsondata.get("DD_REMARK").toString();
				String V_CHG_DT = jsondata.get("CHG_DT") == null ? "" : jsondata.get("CHG_DT").toString().substring(0, 10);
				String V_CONT_DT = jsondata.get("CONT_DT") == null ? "" : jsondata.get("CONT_DT").toString().substring(0, 10);
				String V_MAKER = jsondata.get("MAKER") == null ? "" : jsondata.get("MAKER").toString();
				String V_LOAD_DT = jsondata.get("LOAD_DT") == null ? "" : jsondata.get("LOAD_DT").toString();
				String V_PACKING = jsondata.get("PACKING") == null ? "" : jsondata.get("PACKING").toString();
				
				if ((V_TYPE.equals("C") || V_TYPE.equals("D"))) {
					cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE+"I");//V_TYPE
					cs.setString(3, "");//V_YYYYMM
					cs.setString(4, V_S_BP_CD);//V_S_BP_CD
					cs.setString(5, "");//V_S_BP_NM
					cs.setString(6, "");//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, "");//V_S_PRC
					cs.setString(9, "");//V_REMARK
					cs.setString(10, "");//V_PAY_METH
					cs.setString(11, "");//V_IN_TERMS
					cs.setString(12, "");//V_CP_NO
					cs.setString(13, "");//V_BF_S_PRC
					cs.setString(14, "");//V_S_PRC1
					cs.setString(15, "");//V_S_PRC2
					cs.setString(16, "");//V_UNIT
					cs.setString(17, "");//V_APLY_DT
					cs.setString(18, "");//V_APLY_DT1
					cs.setString(19, "");//V_APLY_DT2
					cs.setString(20, "");//V_CHG_DT
					cs.setString(21, "");//V_DD_CUR
					cs.setString(22, "");//V_DD_PRC
					cs.setString(23, "");//V_DD_DOC_PRC
					cs.setString(24, "");//V_DD_QTY
					cs.setString(25, "");//V_PARAM1
					cs.setString(26, "");//V_PARAM2
					cs.setString(27, "");//V_MAKER
					cs.setString(28, "");//V_LOAD_DT
					cs.setString(29, "");//V_PACKING
					cs.setString(30, V_CONT_DT);//V_CONT_DT
					cs.setString(31, "");//V_PARAM2
					cs.setString(32, "");//V_PARAM3
					cs.setString(33, "");//V_PARAM4
					cs.setString(34, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(35);
					while (rs.next()) {
						V_CP_NO = rs.getString("CP_NO");
					}
				}
				
				cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_S_BP_CD);//V_S_BP_CD
				cs.setString(5, "");//V_S_BP_NM
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, V_S_PRC);//V_S_PRC
				cs.setString(9, V_REMARK);//V_REMARK
				cs.setString(10, V_PAY_METH);//V_PAY_METH
				cs.setString(11, V_IN_TERMS);//V_IN_TERMS
				cs.setString(12, V_CP_NO);//V_CP_NO
				cs.setString(13, V_BF_S_PRC);//V_BF_S_PRC
				cs.setString(14, V_S_PRC1);//V_S_PRC1
				cs.setString(15, V_S_PRC2);//V_S_PRC2
				cs.setString(16, V_UNIT);//V_UNIT
				cs.setString(17, V_APLY_DT);//V_APLY_DT
				cs.setString(18, V_APLY_DT1);//V_APLY_DT1
				cs.setString(19, V_APLY_DT2);//V_APLY_DT2
				cs.setString(20, V_CHG_DT);//V_CHG_DT
				cs.setString(21, V_DD_CUR);//V_DD_CUR
				cs.setString(22, V_DD_PRC);//V_DD_PRC
				cs.setString(23, V_DD_DOC_PRC);//V_DD_DOC_PRC
				cs.setString(24, V_DD_QTY);//V_DD_QTY
				cs.setString(25, V_DD_REMARK);//V_PARAM1
				cs.setString(26, "");//V_PARAM2
				cs.setString(27, V_MAKER);//V_MAKER
				cs.setString(28, V_LOAD_DT);//V_LOAD_DT
				cs.setString(29, V_PACKING);//V_PACKING
				cs.setString(30, V_CONT_DT);//V_CONT_DT
				cs.setString(31, "");//V_PARAM2
				cs.setString(32, "");//V_PARAM3
				cs.setString(33, "");//V_PARAM4
				cs.setString(34, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_CP_NO);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("S1")) {
			
			cs = conn.prepareCall("call USP_003_S_CUST_BP_MAIL_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, "");//V_S_BP_CD
			cs.setString(4, V_S_BP_NM);//V_S_BP_NM
			cs.setString(5, "");//V_EMP_NAME
			cs.setString(6, "");//V_TEL_NO
			cs.setString(7, "");//V_HAND_TEL
			cs.setString(8, "");//V_EMAIL
			cs.setString(9, "");//V_SEND_TYPE
			cs.setString(10, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(11);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("EMP_NAME", rs.getString("EMP_NAME"));
				subObject.put("TEL_NO", rs.getString("TEL_NO"));
				subObject.put("HAND_TEL", rs.getString("HAND_TEL"));
				subObject.put("SEND_TYPE", rs.getString("SEND_TYPE"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SYNC1")) {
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
					String V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					String V_EMP_NAME = hashMap.get("EMP_NAME") == null ? "" : hashMap.get("EMP_NAME").toString();
					String V_TEL_NO = hashMap.get("TEL_NO") == null ? "" : hashMap.get("TEL_NO").toString();
					String V_HAND_TEL = hashMap.get("HAND_TEL") == null ? "" : hashMap.get("HAND_TEL").toString();
					String V_FAX_NO = hashMap.get("FAX_NO") == null ? "" : hashMap.get("FAX_NO").toString();
					String V_EMAIL = hashMap.get("EMAIL") == null ? "" : hashMap.get("EMAIL").toString();
					String V_SEND_TYPE = hashMap.get("SEND_TYPE") == null ? "" : hashMap.get("SEND_TYPE").toString();

					cs = conn.prepareCall("call USP_003_S_CUST_BP_MAIL_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, V_S_BP_CD);//V_S_BP_CD
					cs.setString(4, "");//V_S_BP_NM
					cs.setString(5, V_EMP_NAME);//V_EMP_NAME
					cs.setString(6, V_TEL_NO);//V_TEL_NO
					cs.setString(7, V_HAND_TEL);//V_HAND_TEL
					cs.setString(8, V_EMAIL);//V_EMAIL
					cs.setString(9, V_SEND_TYPE);//V_SEND_TYPE
					cs.setString(10, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				String V_EMP_NAME = jsondata.get("EMP_NAME") == null ? "" : jsondata.get("EMP_NAME").toString();
				String V_TEL_NO = jsondata.get("TEL_NO") == null ? "" : jsondata.get("TEL_NO").toString();
				String V_HAND_TEL = jsondata.get("HAND_TEL") == null ? "" : jsondata.get("HAND_TEL").toString();
				String V_FAX_NO = jsondata.get("FAX_NO") == null ? "" : jsondata.get("FAX_NO").toString();
				String V_EMAIL = jsondata.get("EMAIL") == null ? "" : jsondata.get("EMAIL").toString();
				String V_SEND_TYPE = jsondata.get("SEND_TYPE") == null ? "" : jsondata.get("SEND_TYPE").toString();

				cs = conn.prepareCall("call USP_003_S_CUST_BP_MAIL_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, V_S_BP_CD);//V_S_BP_CD
				cs.setString(4, "");//V_S_BP_NM
				cs.setString(5, V_EMP_NAME);//V_EMP_NAME
				cs.setString(6, V_TEL_NO);//V_TEL_NO
				cs.setString(7, V_HAND_TEL);//V_HAND_TEL
				cs.setString(8, V_EMAIL);//V_EMAIL
				cs.setString(9, V_SEND_TYPE);//V_SEND_TYPE
				cs.setString(10, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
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


