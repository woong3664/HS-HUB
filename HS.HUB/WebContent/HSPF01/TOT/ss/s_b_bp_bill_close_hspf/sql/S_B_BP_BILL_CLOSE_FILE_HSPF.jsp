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
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toString();
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		/* 파일업로드 */
		V_TYPE = "I";
		V_COMP_ID = "HSN";
		request.setCharacterEncoding("utf-8");
		String[] findList = { "#", "+", "&", "%", " " };
		String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

		String data = request.getParameter("data");
		data = StringUtils.replaceEach(data, findList, replList);
		String jsonData = URLDecoder.decode(data, "UTF-8");
		String RESULT = "";
		if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
			JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);
			for (int i = 0; i < jsonAr.size(); i++) {
				HashMap hashMap = (HashMap) jsonAr.get(i);
				String V_BILL_DT = hashMap.get("V_BILL_DT") == null ? "" : hashMap.get("V_BILL_DT").toString().substring(0, 10);
				String V_SALE_TYPE_NM = hashMap.get("V_SALE_TYPE_NM") == null ? "" : hashMap.get("V_SALE_TYPE_NM").toString();
				String V_BP_NM = hashMap.get("V_BP_NM") == null ? "" : hashMap.get("V_BP_NM").toString();
				String V_ITEM_CD = hashMap.get("V_ITEM_CD") == null ? "" : hashMap.get("V_ITEM_CD").toString();
				String V_DN_QTY = hashMap.get("V_DN_QTY") == null ? "" : hashMap.get("V_DN_QTY").toString();
				String V_DN_PRC = hashMap.get("V_DN_PRC") == null ? "" : hashMap.get("V_DN_PRC").toString();
				String V_DN_AMT = hashMap.get("V_DN_AMT") == null ? "" : hashMap.get("V_DN_AMT").toString();
				String V_PAY_METH_NM = hashMap.get("V_PAY_METH_NM") == null ? "" : hashMap.get("V_PAY_METH_NM").toString();
				String V_TO_SALES_GRP_NM = hashMap.get("V_TO_SALES_GRP_NM") == null ? "" : hashMap.get("V_TO_SALES_GRP_NM").toString();
				String V_VAT_TYPE = hashMap.get("V_VAT_TYPE") == null ? "" : hashMap.get("V_VAT_TYPE").toString();
				String V_REMARK = hashMap.get("V_REMARK") == null ? "" : hashMap.get("V_REMARK").toString();
				String V_DN_NO = hashMap.get("V_DN_NO") == null ? "" : hashMap.get("V_DN_NO").toString();
				String V_DN_SEQ = hashMap.get("V_DN_SEQ") == null ? "" : hashMap.get("V_DN_SEQ").toString();
				String V_IN_TERMS_NM = hashMap.get("V_IN_TERMS_NM") == null ? "" : hashMap.get("V_IN_TERMS_NM").toString();
				String V_CUR = hashMap.get("V_CUR") == null ? "" : hashMap.get("V_CUR").toString();
				String V_XCHG_RT = hashMap.get("V_XCHG_RT") == null ? "" : hashMap.get("V_XCHG_RT").toString();
				String V_VAT_INC = hashMap.get("V_VAT_INC") == null ? "" : hashMap.get("V_VAT_INC").toString();
				String V_DN_ISSUE_DT = hashMap.get("V_DN_ISSUE_DT") == null ? "" : hashMap.get("V_DN_ISSUE_DT").toString().substring(0, 10);
				String V_TAX_CD = hashMap.get("V_TAX_CD") == null ? "" : hashMap.get("V_TAX_CD").toString();
				String V_CFM_YN = hashMap.get("V_CFM_YN") == null ? "" : hashMap.get("V_CFM_YN").toString();
				String V_COST_CD = hashMap.get("V_COST_CD") == null ? "" : hashMap.get("V_COST_CD").toString();
				String V_VAT_AMT = hashMap.get("V_VAT_AMT") == null ? "" : hashMap.get("V_VAT_AMT").toString();
				String V_BILL_LOC_AMT = hashMap.get("V_BILL_LOC_AMT") == null ? "" : hashMap.get("V_BILL_LOC_AMT").toString();
				String V_BILL_NO = request.getParameter("V_BILL_NO") == null ? "" : request.getParameter("V_BILL_NO").toString();
				String V_BF_BP_NM = request.getParameter("V_BF_BP_NM") == null ? "" : request.getParameter("V_BF_BP_NM").toString();
				String V_USR_ID = hashMap.get("V_USR_ID") == null ? "" : hashMap.get("V_USR_ID").toString();

				cs = conn.prepareCall("call USP_S_B_BP_BILL_CLOSE_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);
				cs.setString(2, V_TYPE);
				cs.setString(3, V_BILL_DT);
				cs.setString(4, V_SALE_TYPE_NM);
				cs.setString(5, V_BP_NM);
				cs.setString(6, V_ITEM_CD);
				cs.setString(7, V_DN_QTY);
				cs.setString(8, V_DN_PRC);
				cs.setString(9, V_DN_AMT);
				cs.setString(10, V_PAY_METH_NM);
				cs.setString(11, V_TO_SALES_GRP_NM);
				cs.setString(12, V_VAT_TYPE);
				cs.setString(13, V_REMARK);
				cs.setString(14, V_DN_NO);
				cs.setString(15, V_DN_SEQ);
				cs.setString(16, V_IN_TERMS_NM);
				cs.setString(17, V_CUR);
				cs.setString(18, V_XCHG_RT);
				cs.setString(19, V_VAT_INC);
				cs.setString(20, V_DN_ISSUE_DT);
				cs.setString(21, V_TAX_CD);
				cs.setString(22, V_CFM_YN);
				cs.setString(23, V_COST_CD);
				cs.setString(24, V_VAT_AMT);
				cs.setString(25, V_BILL_LOC_AMT);
				cs.setString(26, V_BILL_NO);
				cs.setString(27, V_BF_BP_NM);
				cs.setString(28, V_USR_ID);
				cs.registerOutParameter(29, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

			}
		} else {

			JSONObject jsondata = JSONObject.fromObject(jsonData);

			String V_BILL_DT = jsondata.get("V_BILL_DT") == null ? "" : jsondata.get("V_BILL_DT").toString().substring(0, 10);
			String V_SALE_TYPE_NM = jsondata.get("V_SALE_TYPE_NM") == null ? "" : jsondata.get("V_SALE_TYPE_NM").toString();
			String V_BP_NM = jsondata.get("V_BP_NM") == null ? "" : jsondata.get("V_BP_NM").toString();
			String V_ITEM_CD = jsondata.get("V_ITEM_CD") == null ? "" : jsondata.get("V_ITEM_CD").toString();
			String V_DN_QTY = jsondata.get("V_DN_QTY") == null ? "" : jsondata.get("V_DN_QTY").toString();
			String V_DN_PRC = jsondata.get("V_DN_PRC") == null ? "" : jsondata.get("V_DN_PRC").toString();
			String V_DN_AMT = jsondata.get("V_DN_AMT") == null ? "" : jsondata.get("V_DN_AMT").toString();
			String V_PAY_METH_NM = jsondata.get("V_PAY_METH_NM") == null ? "" : jsondata.get("V_PAY_METH_NM").toString();
			String V_TO_SALES_GRP_NM = jsondata.get("V_TO_SALES_GRP_NM") == null ? "" : jsondata.get("V_TO_SALES_GRP_NM").toString();
			String V_VAT_TYPE = jsondata.get("V_VAT_TYPE") == null ? "" : jsondata.get("V_VAT_TYPE").toString();
			String V_REMARK = jsondata.get("V_REMARK") == null ? "" : jsondata.get("V_REMARK").toString();
			String V_DN_NO = jsondata.get("V_DN_NO") == null ? "" : jsondata.get("V_DN_NO").toString();
			String V_DN_SEQ = jsondata.get("V_DN_SEQ") == null ? "" : jsondata.get("V_DN_SEQ").toString();
			String V_IN_TERMS_NM = jsondata.get("V_IN_TERMS_NM") == null ? "" : jsondata.get("V_IN_TERMS_NM").toString();
			String V_CUR = jsondata.get("V_CUR") == null ? "" : jsondata.get("V_CUR").toString();
			String V_XCHG_RT = jsondata.get("V_XCHG_RT") == null ? "" : jsondata.get("V_XCHG_RT").toString();
			String V_VAT_INC = jsondata.get("V_VAT_INC") == null ? "" : jsondata.get("V_VAT_INC").toString();
			String V_DN_ISSUE_DT = jsondata.get("V_DN_ISSUE_DT") == null ? "" : jsondata.get("V_DN_ISSUE_DT").toString().substring(0, 10);
			String V_TAX_CD = jsondata.get("V_TAX_CD") == null ? "" : jsondata.get("V_TAX_CD").toString();
			String V_CFM_YN = jsondata.get("V_CFM_YN") == null ? "" : jsondata.get("V_CFM_YN").toString();
			String V_COST_CD = jsondata.get("V_COST_CD") == null ? "" : jsondata.get("V_COST_CD").toString();
			String V_VAT_AMT = jsondata.get("V_VAT_AMT") == null ? "" : jsondata.get("V_VAT_AMT").toString();
			String V_BILL_LOC_AMT = jsondata.get("V_BILL_LOC_AMT") == null ? "" : jsondata.get("V_BILL_LOC_AMT").toString();
			String V_BILL_NO = request.getParameter("V_BILL_NO") == null ? "" : request.getParameter("V_BILL_NO").toString();
			String V_BF_BP_NM = request.getParameter("V_BF_BP_NM") == null ? "" : request.getParameter("V_BF_BP_NM").toString();
			String V_USR_ID = jsondata.get("V_USR_ID") == null ? "" : jsondata.get("V_USR_ID").toString();

			cs = conn.prepareCall("call USP_S_B_BP_BILL_CLOSE_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_BILL_DT);
			cs.setString(4, V_SALE_TYPE_NM);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_ITEM_CD);
			cs.setString(7, V_DN_QTY);
			cs.setString(8, V_DN_PRC);
			cs.setString(9, V_DN_AMT);
			cs.setString(10, V_PAY_METH_NM);
			cs.setString(11, V_TO_SALES_GRP_NM);
			cs.setString(12, V_VAT_TYPE);
			cs.setString(13, V_REMARK);
			cs.setString(14, V_DN_NO);
			cs.setString(15, V_DN_SEQ);
			cs.setString(16, V_IN_TERMS_NM);
			cs.setString(17, V_CUR);
			cs.setString(18, V_XCHG_RT);
			cs.setString(19, V_VAT_INC);
			cs.setString(20, V_DN_ISSUE_DT);
			cs.setString(21, V_TAX_CD);
			cs.setString(22, V_CFM_YN);
			cs.setString(23, V_COST_CD);
			cs.setString(24, V_VAT_AMT);
			cs.setString(25, V_BILL_LOC_AMT);
			cs.setString(26, V_BILL_NO);
			cs.setString(27, V_BF_BP_NM);
			cs.setString(28, V_USR_ID);
			cs.registerOutParameter(29, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

		}
		response.setContentType("text/plain; charset=UTF-8");

		PrintWriter pw = response.getWriter();
		pw.print("success");
		pw.flush();
		pw.close();

	} catch (Exception e) {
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
