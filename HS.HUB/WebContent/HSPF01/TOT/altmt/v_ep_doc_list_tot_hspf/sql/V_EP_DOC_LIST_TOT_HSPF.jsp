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
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
	String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
	String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
	String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").substring(0, 10);
	String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").substring(0, 10);

	try {
		if (V_TYPE.equals("SYNC")) {
			String V_DOC_NO = request.getParameter("V_DOC_NO") == null ? "" : request.getParameter("V_DOC_NO");
			String V_DOC_NAME = request.getParameter("V_DOC_NAME") == null ? "" : request.getParameter("V_DOC_NAME");
			String V_TABLE_NAME = request.getParameter("V_TABLE_NAME") == null ? "" : request.getParameter("V_TABLE_NAME");
			String V_APPROV_DT = request.getParameter("V_APPROV_DT") == null ? "" : request.getParameter("V_APPROV_DT");
			String V_REQ_DEPT_NM = request.getParameter("V_REQ_DEPT_NM") == null ? "" : request.getParameter("V_REQ_DEPT_NM");
			String V_REQ_USR_NM = request.getParameter("V_REQ_USR_NM") == null ? "" : request.getParameter("V_REQ_USR_NM");
			String V_CGP_USR_NM = request.getParameter("V_CGP_USR_NM") == null ? "" : request.getParameter("V_CGP_USR_NM");
			String V_TITLE = request.getParameter("V_TITLE") == null ? "" : request.getParameter("V_TITLE");
			String V_QC_REASON = request.getParameter("V_QC_REASON") == null ? "" : request.getParameter("V_QC_REASON");
			String V_NEW_ITEM_CD = request.getParameter("V_NEW_ITEM_CD") == null ? "" : request.getParameter("V_NEW_ITEM_CD");
			String V_NEW_ITEM_NM = request.getParameter("V_NEW_ITEM_NM") == null ? "" : request.getParameter("V_NEW_ITEM_NM");
			String V_NEW_ITEM_TYPE = request.getParameter("V_NEW_ITEM_TYPE") == null ? "" : request.getParameter("V_NEW_ITEM_TYPE");
			String V_NEW_REMARK = request.getParameter("V_NEW_REMARK") == null ? "" : request.getParameter("V_NEW_REMARK");
			String V_CUR_ITEM_CD = request.getParameter("V_CUR_ITEM_CD") == null ? "" : request.getParameter("V_CUR_ITEM_CD");
			String V_CUR_ITEM_NM = request.getParameter("V_CUR_ITEM_NM") == null ? "" : request.getParameter("V_CUR_ITEM_NM");
			String V_CHG_ITEM_CD = request.getParameter("V_CHG_ITEM_CD") == null ? "" : request.getParameter("V_CHG_ITEM_CD");
			String V_CHG_ITEM_NM = request.getParameter("V_CHG_ITEM_NM") == null ? "" : request.getParameter("V_CHG_ITEM_NM");
			String V_ITEM_TYPE = request.getParameter("V_ITEM_TYPE") == null ? "" : request.getParameter("V_ITEM_TYPE");
			String V_CHG_REMARK = request.getParameter("V_CHG_REMARK") == null ? "" : request.getParameter("V_CHG_REMARK");
			String V_APPLY_MIX_NM = request.getParameter("V_APPLY_MIX_NM") == null ? "" : request.getParameter("V_APPLY_MIX_NM");
			String V_APPLY_ITEM_NM = request.getParameter("V_APPLY_ITEM_NM") == null ? "" : request.getParameter("V_APPLY_ITEM_NM");
			String V_USE_REASON = request.getParameter("V_USE_REASON") == null ? "" : request.getParameter("V_USE_REASON");
			String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
			String V_FR_USE_NM1 = request.getParameter("V_FR_USE_NM1") == null ? "" : request.getParameter("V_FR_USE_NM1");
			String V_FR_USE_QTY1 = request.getParameter("V_FR_USE_QTY1") == null ? "" : request.getParameter("V_FR_USE_QTY1");
			String V_FR_USE_NM2 = request.getParameter("V_FR_USE_NM2") == null ? "" : request.getParameter("V_FR_USE_NM2");
			String V_FR_USE_QTY2 = request.getParameter("V_FR_USE_QTY2") == null ? "" : request.getParameter("V_FR_USE_QTY2");
			String V_FR_USE_NM3 = request.getParameter("V_FR_USE_NM3") == null ? "" : request.getParameter("V_FR_USE_NM3");
			String V_FR_USE_QTY3 = request.getParameter("V_FR_USE_QTY3") == null ? "" : request.getParameter("V_FR_USE_QTY3");
			String V_FR_USE_NM4 = request.getParameter("V_FR_USE_NM4") == null ? "" : request.getParameter("V_FR_USE_NM4");
			String V_FR_USE_QTY4 = request.getParameter("V_FR_USE_QTY4") == null ? "" : request.getParameter("V_FR_USE_QTY4");
			String V_FR_USE_NM5 = request.getParameter("V_FR_USE_NM5") == null ? "" : request.getParameter("V_FR_USE_NM5");
			String V_FR_USE_QTY5 = request.getParameter("V_FR_USE_QTY5") == null ? "" : request.getParameter("V_FR_USE_QTY5");
			String V_FR_USE_NM6 = request.getParameter("V_FR_USE_NM6") == null ? "" : request.getParameter("V_FR_USE_NM6");
			String V_FR_USE_QTY6 = request.getParameter("V_FR_USE_QTY6") == null ? "" : request.getParameter("V_FR_USE_QTY6");
			String V_FR_USE_NM7 = request.getParameter("V_FR_USE_NM7") == null ? "" : request.getParameter("V_FR_USE_NM7");
			String V_FR_USE_QTY7 = request.getParameter("V_FR_USE_QTY7") == null ? "" : request.getParameter("V_FR_USE_QTY7");
			String V_REMARK = request.getParameter("V_REMARK") == null ? "" : request.getParameter("V_REMARK");
			String V_ATTACH_FILE = request.getParameter("V_ATTACH_FILE") == null ? "" : request.getParameter("V_ATTACH_FILE");
			String V_USR_NM = request.getParameter("V_USR_NM") == null ? "" : request.getParameter("V_USR_NM");
			
			cs = conn.prepareCall("call USP_003_V_EP_DOC_LIST_TOT_HSPF2(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);
			cs.setString(2, V_COMP_ID );
			cs.setString(3, V_DOC_NO);
			cs.setString(4, V_DOC_NAME);
			cs.setString(5, V_TABLE_NAME);
			cs.setString(6, V_APPROV_DT);
			cs.setString(7, V_REQ_DEPT_NM);
			cs.setString(8, V_REQ_USR_NM);
			cs.setString(9, V_CGP_USR_NM);
			cs.setString(10, V_TITLE);
			cs.setString(11, V_QC_REASON);
			cs.setString(12, V_NEW_ITEM_CD);
			cs.setString(13, V_NEW_ITEM_NM);
			cs.setString(14, V_NEW_ITEM_TYPE);
			cs.setString(15, V_NEW_REMARK);
			cs.setString(16, V_CUR_ITEM_CD);
			cs.setString(17, V_CUR_ITEM_NM);
			cs.setString(18, V_CHG_ITEM_CD);
			cs.setString(19, V_CHG_ITEM_NM);
			cs.setString(20, V_ITEM_TYPE);
			cs.setString(21, V_CHG_REMARK);
			cs.setString(22, V_APPLY_MIX_NM);
			cs.setString(23, V_APPLY_ITEM_NM);
			cs.setString(24, V_USE_REASON);
			cs.setString(25, V_S_BP_NM);
			cs.setString(26, V_FR_USE_NM1);
			cs.setString(27, V_FR_USE_QTY1);
			cs.setString(28, V_FR_USE_NM2);
			cs.setString(29, V_FR_USE_QTY2);
			cs.setString(30, V_FR_USE_NM3);
			cs.setString(31, V_FR_USE_QTY3);
			cs.setString(32, V_FR_USE_NM4);
			cs.setString(33, V_FR_USE_QTY4);
			cs.setString(34, V_FR_USE_NM5);
			cs.setString(35, V_FR_USE_QTY5);
			cs.setString(36, V_FR_USE_NM6);
			cs.setString(37, V_FR_USE_QTY6);
			cs.setString(38, V_FR_USE_NM7);
			cs.setString(39, V_FR_USE_QTY7);
			cs.setString(40, V_REMARK);
			cs.setString(41, V_ATTACH_FILE);
			cs.setString(42, V_USR_NM);
			cs.setString(43, V_USR_ID);
			cs.executeQuery();

			jsonObject.put("success", true);
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else {
			if(V_TYPE.equals("S")) {
				//Grid 조회
				cs = conn.prepareCall("call USP_003_V_EP_DOC_LIST_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
				callProcedure(cs, V_COMP_ID, V_TYPE, V_FROM_DT, V_TO_DT, "", "", "", "");
				rs = (ResultSet)cs.getObject(9);
				while(rs.next()) {
					subObject = new JSONObject();
					subObject.put("TYPE", rs.getString("TYPE"));
					subObject.put("DOC_NO", rs.getString("DOC_NO"));
					subObject.put("DOC_NAME", rs.getString("DOC_NAME"));
					subObject.put("TABLE_NAME", rs.getString("TABLE_NAME"));
					subObject.put("TITLE", rs.getString("TITLE"));
					subObject.put("INSRT_DT", rs.getString("INSRT_DT"));
					subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
					subObject.put("CHG_ITEM", rs.getString("CHG_ITEM"));
					subObject.put("REQ_DEPT_NM", rs.getString("REQ_DEPT_NM"));
					subObject.put("REQ_USR_NM", rs.getString("REQ_USR_NM"));
					subObject.put("REMARK", rs.getString("REMARK"));
					jsonArray.add(subObject);
				}
			} else if(V_TYPE.equals("SD")) {
				//Detail 조회
				String V_DOC_NO = request.getParameter("V_DOC_NO") == null ? "" : request.getParameter("V_DOC_NO");
				String V_DOC_NAME = request.getParameter("V_DOC_NAME") == null ? "" : request.getParameter("V_DOC_NAME");
				String V_TABLE_NAME = request.getParameter("V_TABLE_NAME") == null ? "" : request.getParameter("V_TABLE_NAME");
				String V_USR_NM = request.getParameter("V_USR_NM") == null ? "" : request.getParameter("V_USR_NM");

				cs = conn.prepareCall("call USP_003_V_EP_DOC_LIST_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
				callProcedure(cs, V_COMP_ID, V_TYPE, V_FROM_DT, V_TO_DT, V_DOC_NO, V_DOC_NAME, V_TABLE_NAME, V_USR_NM);
				rs = (ResultSet)cs.getObject(9);
				while(rs.next()) {
					subObject = new JSONObject();
					subObject.put("DOC_NAME", rs.getString("DOC_NAME"));
					subObject.put("DOC_NO", rs.getString("DOC_NO"));
					subObject.put("APPROV_DT", rs.getString("APPROV_DT"));
					subObject.put("REQ_DEPT_NM", rs.getString("REQ_DEPT_NM"));
					subObject.put("REQ_USR_NM", rs.getString("REQ_USR_NM"));
					subObject.put("CGP_USR_NM", rs.getString("CGP_USR_NM"));
					
					subObject.put("TITLE", rs.getString("TITLE"));
					subObject.put("QC_REASON", rs.getString("QC_REASON"));
					subObject.put("NEW_ITEM_CD", rs.getString("NEW_ITEM_CD"));
					subObject.put("NEW_ITEM_NM", rs.getString("NEW_ITEM_NM"));
					subObject.put("NEW_ITEM_TYPE", rs.getString("NEW_ITEM_TYPE"));
					subObject.put("NEW_REMARK", rs.getString("NEW_REMARK"));
					subObject.put("CUR_ITEM_CD", rs.getString("CUR_ITEM_CD"));
					subObject.put("CUR_ITEM_NM", rs.getString("CUR_ITEM_NM"));
					subObject.put("CHG_ITEM_CD", rs.getString("CHG_ITEM_CD"));
					subObject.put("CHG_ITEM_NM", rs.getString("CHG_ITEM_NM"));
					subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
					subObject.put("CHG_REMARK", rs.getString("CHG_REMARK"));

					subObject.put("APPLY_MIX_NM", rs.getString("APPLY_MIX_NM"));
					subObject.put("APPLY_ITEM_NM", rs.getString("APPLY_ITEM_NM"));
					subObject.put("USE_REASON", rs.getString("USE_REASON"));
					subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
					subObject.put("FR_USE_NM1", rs.getString("FR_USE_NM1"));
					subObject.put("FR_USE_QTY1", rs.getString("FR_USE_QTY1"));
					subObject.put("FR_USE_NM2", rs.getString("FR_USE_NM2"));
					subObject.put("FR_USE_QTY2", rs.getString("FR_USE_QTY2"));
					subObject.put("FR_USE_NM3", rs.getString("FR_USE_NM3"));
					subObject.put("FR_USE_QTY3", rs.getString("FR_USE_QTY3"));
					subObject.put("FR_USE_NM4", rs.getString("FR_USE_NM4"));
					subObject.put("FR_USE_QTY4", rs.getString("FR_USE_QTY4"));
					subObject.put("FR_USE_NM5", rs.getString("FR_USE_NM5"));
					subObject.put("FR_USE_QTY5", rs.getString("FR_USE_QTY5"));
					subObject.put("FR_USE_NM6", rs.getString("FR_USE_NM6"));
					subObject.put("FR_USE_QTY6", rs.getString("FR_USE_QTY6"));
					subObject.put("FR_USE_NM7", rs.getString("FR_USE_NM7"));
					subObject.put("FR_USE_QTY7", rs.getString("FR_USE_QTY7"));

					subObject.put("REMARK", rs.getString("REMARK"));
					subObject.put("ATTACH_FILE", rs.getString("ATTACH_FILE"));

					jsonArray.add(subObject);
				}
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		}
	} catch (Exception e) {
		System.out.println("======BI_B_OV_ACCT_HSPF_ERROR=====");
		System.out.println("V_TYPE: " + V_TYPE);
		System.out.println("V_USR_ID: " + V_USR_ID);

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

<%!
	void callProcedure(CallableStatement cs, String V_COMP_ID, String V_TYPE, String V_FROM_DT, String V_TO_DT, String V_DOC_NO, String V_DOC_NAME, String V_TABLE_NAME, String V_USR_NM ) throws Exception{
		cs.setString(1, V_COMP_ID);
		cs.setString(2, V_TYPE);
		cs.setString(3, V_FROM_DT);
		cs.setString(4, V_TO_DT);
		cs.setString(5, V_DOC_NO);
		cs.setString(6, V_DOC_NAME);
		cs.setString(7, V_TABLE_NAME);
		cs.setString(8, V_USR_NM);
		cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
		cs.executeQuery();
	}
%>