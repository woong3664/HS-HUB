<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@page import="java.io.File"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>
<%@page import="java.util.Iterator"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Arrays"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_CLASS = request.getParameter("V_CLASS") == null ? "" : request.getParameter("V_CLASS");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").substring(0, 10);
		
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").substring(0, 10);
		String V_FILE_NAME = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");

		if (V_TYPE.equals("TOT")) {
			if (V_CLASS.equals("NUM")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "S");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("GL_NO", rs.getString("GL_NO"));
					subObject.put("ITEM_SEQ", rs.getString("ITEM_SEQ"));
					subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
					subObject.put("COST_NM", rs.getString("COST_NM"));
					subObject.put("GP_NM", rs.getString("GP_NM"));
					subObject.put("ACCT_CD", rs.getString("ACCT_CD"));
					subObject.put("ACCT_NM", rs.getString("ACCT_NM"));
					subObject.put("ITEM_DESC", rs.getString("ITEM_DESC"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					subObject.put("CR_LOC_AMT", rs.getString("CR_LOC_AMT"));
					subObject.put("CTRL1", rs.getString("CTRL1"));
					subObject.put("CTRL2", rs.getString("CTRL2"));
					subObject.put("CTRL3", rs.getString("CTRL3"));
					subObject.put("CTRL4", rs.getString("CTRL4"));
					subObject.put("CTRL5", rs.getString("CTRL5"));
					subObject.put("CTRL6", rs.getString("CTRL6"));
					subObject.put("CTRL7", rs.getString("CTRL7"));
					subObject.put("CTRL8", rs.getString("CTRL8"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
	
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "S");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));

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
		} else if (V_TYPE.equals("ACCT")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "A");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("GP_CD", rs.getString("GP_CD"));
					subObject.put("GP_NM", rs.getString("GP_NM"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "A");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				ArrayList<String> TEMP_GP_NM_ARR = new ArrayList<>(Arrays.asList("운반비", "수출비용", "보험료", "보관료"));
				ArrayList<String> GP_NM_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> DR_LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_DR_LOC_AMT_ARR = new ArrayList<>();

				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "A");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					GP_NM_ARR.add(rs.getString("GP_NM"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					DR_LOC_AMT_ARR.add(rs.getString("DR_LOC_AMT"));
					E_DR_LOC_AMT_ARR.add(rs.getString("E_DR_LOC_AMT"));
				}
				
				if (GP_NM_ARR.size() > 0) {
					for (int i = 0; i < TEMP_GP_NM_ARR.size(); ++i) {
						if (GP_NM_ARR.contains(TEMP_GP_NM_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(GP_NM_ARR.indexOf(TEMP_GP_NM_ARR.get(i))));
							subObject.put("DR_LOC_AMT", DR_LOC_AMT_ARR.get(GP_NM_ARR.indexOf(TEMP_GP_NM_ARR.get(i))));
							subObject.put("E_DR_LOC_AMT", E_DR_LOC_AMT_ARR.get(GP_NM_ARR.indexOf(TEMP_GP_NM_ARR.get(i))));
							subObject.put("GP_NM", GP_NM_ARR.get(GP_NM_ARR.indexOf(TEMP_GP_NM_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("DR_LOC_AMT", "0");
							subObject.put("E_DR_LOC_AMT", "0");
							subObject.put("GP_NM", TEMP_GP_NM_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		} else if (V_TYPE.equals("DEPT")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "D");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DEPT_CD", rs.getString("DEPT_CD"));
					subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "D");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));
					subObject.put("DR_LOC_AMT8", rs.getString("DR_LOC_AMT8"));

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				
				ArrayList<String> TEMP_DEPT_NM_ARR = new ArrayList<>(Arrays.asList("재무팀", "글로벌정보화팀", "글로벌SCM팀", "E-MARKET팀","화학팀", "식품팀", "산업물자팀", "전략구매팀"));
				ArrayList<String> DEPT_NM_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> DR_LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_DR_LOC_AMT_ARR = new ArrayList<>();
				
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "D");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					DEPT_NM_ARR.add(rs.getString("DEPT_NM"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					DR_LOC_AMT_ARR.add(rs.getString("DR_LOC_AMT"));
					E_DR_LOC_AMT_ARR.add(rs.getString("E_DR_LOC_AMT"));
				}
				
				if (DEPT_NM_ARR.size() > 0) {
					for (int i = 0; i < TEMP_DEPT_NM_ARR.size(); ++i) {
						if (DEPT_NM_ARR.contains(TEMP_DEPT_NM_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(DEPT_NM_ARR.indexOf(TEMP_DEPT_NM_ARR.get(i))));
							subObject.put("DR_LOC_AMT", DR_LOC_AMT_ARR.get(DEPT_NM_ARR.indexOf(TEMP_DEPT_NM_ARR.get(i))));
							subObject.put("E_DR_LOC_AMT", E_DR_LOC_AMT_ARR.get(DEPT_NM_ARR.indexOf(TEMP_DEPT_NM_ARR.get(i))));
							subObject.put("DEPT_NM", DEPT_NM_ARR.get(DEPT_NM_ARR.indexOf(TEMP_DEPT_NM_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("DR_LOC_AMT", "0");
							subObject.put("E_DR_LOC_AMT", "0");
							subObject.put("DEPT_NM", TEMP_DEPT_NM_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		}
		else if (V_TYPE.equals("COST")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "C");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("COST_CD", rs.getString("COST_CD"));
					subObject.put("COST_NM", rs.getString("COST_NM"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "C");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));
					subObject.put("DR_LOC_AMT8", rs.getString("DR_LOC_AMT8"));
					subObject.put("DR_LOC_AMT9", rs.getString("DR_LOC_AMT9"));
					subObject.put("DR_LOC_AMT10", rs.getString("DR_LOC_AMT10"));

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				ArrayList<String> TEMP_COST_NM_ARR = new ArrayList<>(Arrays.asList("MRO","화학원자재","자동차부품","H-BEAM","철근","산업물자팀","수입육(서울대행수입)","수입육(서울직판수입)","수입육(서울직판내수)","회사공통"));
				ArrayList<String> COST_NM_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> DR_LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_DR_LOC_AMT_ARR = new ArrayList<>();
				
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "C");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					COST_NM_ARR.add(rs.getString("COST_NM"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					DR_LOC_AMT_ARR.add(rs.getString("DR_LOC_AMT"));
					E_DR_LOC_AMT_ARR.add(rs.getString("E_DR_LOC_AMT"));
				}
				
				if (COST_NM_ARR.size() > 0) {
					for (int i = 0; i < TEMP_COST_NM_ARR.size(); ++i) {
						if (COST_NM_ARR.contains(TEMP_COST_NM_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(COST_NM_ARR.indexOf(TEMP_COST_NM_ARR.get(i))));
							subObject.put("DR_LOC_AMT", DR_LOC_AMT_ARR.get(COST_NM_ARR.indexOf(TEMP_COST_NM_ARR.get(i))));
							subObject.put("E_DR_LOC_AMT", E_DR_LOC_AMT_ARR.get(COST_NM_ARR.indexOf(TEMP_COST_NM_ARR.get(i))));
							subObject.put("COST_NM", COST_NM_ARR.get(COST_NM_ARR.indexOf(TEMP_COST_NM_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("DR_LOC_AMT", "0");
							subObject.put("E_DR_LOC_AMT", "0");
							subObject.put("COST_NM", TEMP_COST_NM_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		} else if (V_TYPE.equals("BPCD")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "B");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "B");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));
					subObject.put("DR_LOC_AMT8", rs.getString("DR_LOC_AMT8"));
					subObject.put("DR_LOC_AMT9", rs.getString("DR_LOC_AMT9"));
					subObject.put("DR_LOC_AMT10", rs.getString("DR_LOC_AMT10"));
					subObject.put("DR_LOC_AMT11", rs.getString("DR_LOC_AMT11"));

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				ArrayList<String> TEMP_BP_NM_ARR = new ArrayList<>(Arrays.asList("HSNA","HSAM","HSMI","HWI","HSNI","HSVINA","HSTN","HSD","RACHGIA","창고보관료","기타"));
				ArrayList<String> BP_NM_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> DR_LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_DR_LOC_AMT_ARR = new ArrayList<>();
				
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "B");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					BP_NM_ARR.add(rs.getString("BP_NM"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					DR_LOC_AMT_ARR.add(rs.getString("DR_LOC_AMT"));
					E_DR_LOC_AMT_ARR.add(rs.getString("E_DR_LOC_AMT"));
				}
				
				if (BP_NM_ARR.size() > 0) {
					for (int i = 0; i < TEMP_BP_NM_ARR.size(); ++i) {
						if (BP_NM_ARR.contains(TEMP_BP_NM_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("DR_LOC_AMT", DR_LOC_AMT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("E_DR_LOC_AMT", E_DR_LOC_AMT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("BP_NM", BP_NM_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("DR_LOC_AMT", "0");
							subObject.put("E_DR_LOC_AMT", "0");
							subObject.put("BP_NM", TEMP_BP_NM_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		} else if (V_TYPE.equals("SCM")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "M");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "M");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				ArrayList<String> TEMP_BP_NM_ARR = new ArrayList<>(Arrays.asList("HSNA","HSAM","HSMI","HSNI","HSTN","HSNM","기타"));
				ArrayList<String> BP_NM_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> DR_LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_DR_LOC_AMT_ARR = new ArrayList<>();
				
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "M");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					BP_NM_ARR.add(rs.getString("BP_NM"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					DR_LOC_AMT_ARR.add(rs.getString("DR_LOC_AMT"));
					E_DR_LOC_AMT_ARR.add(rs.getString("E_DR_LOC_AMT"));
				}
				
				if (BP_NM_ARR.size() > 0) {
					for (int i = 0; i < TEMP_BP_NM_ARR.size(); ++i) {
						if (BP_NM_ARR.contains(TEMP_BP_NM_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("DR_LOC_AMT", DR_LOC_AMT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("E_DR_LOC_AMT", E_DR_LOC_AMT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("BP_NM", BP_NM_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("DR_LOC_AMT", "0");
							subObject.put("E_DR_LOC_AMT", "0");
							subObject.put("BP_NM", TEMP_BP_NM_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		} else if (V_TYPE.equals("SCMD")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("MENU", rs.getString("MENU"));
					subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
					subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
					subObject.put("SUM_AMT", rs.getString("SUM_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("LOC_AMT1", rs.getString("LOC_AMT1"));
					subObject.put("LOC_AMT2", rs.getString("LOC_AMT2"));
					subObject.put("LOC_AMT3", rs.getString("LOC_AMT3"));
					subObject.put("LOC_AMT4", rs.getString("LOC_AMT4"));
					subObject.put("LOC_AMT5", rs.getString("LOC_AMT5"));

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				ArrayList<String> TEMP_MENU_ARR = new ArrayList<>(Arrays.asList("해상운임","부대비용","수출지운송비","도착지비용","도착지운송비"));
				ArrayList<String> MENU_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_LOC_AMT_ARR = new ArrayList<>();
				
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);

				while (rs.next()) {
					MENU_ARR.add(rs.getString("MENU"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					LOC_AMT_ARR.add(rs.getString("LOC_AMT"));
					E_LOC_AMT_ARR.add(rs.getString("E_LOC_AMT"));
					System.out.println(rs.getString("GL_DT"));
					System.out.println(rs.getString("MENU"));
					System.out.println(rs.getString("LOC_AMT"));
					System.out.println(rs.getString("E_LOC_AMT"));
				}
				
				if (MENU_ARR.size() > 0) {
					for (int i = 0; i < TEMP_MENU_ARR.size(); ++i) {
						if (MENU_ARR.contains(TEMP_MENU_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(MENU_ARR.indexOf(TEMP_MENU_ARR.get(i))));
							subObject.put("LOC_AMT", LOC_AMT_ARR.get(MENU_ARR.indexOf(TEMP_MENU_ARR.get(i))));
							subObject.put("E_LOC_AMT", E_LOC_AMT_ARR.get(MENU_ARR.indexOf(TEMP_MENU_ARR.get(i))));
							subObject.put("MENU", MENU_ARR.get(MENU_ARR.indexOf(TEMP_MENU_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("LOC_AMT", "0");
							subObject.put("E_LOC_AMT", "0");
							subObject.put("MENU", TEMP_MENU_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		} else if (V_TYPE.equals("S_FT")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("FT20_AMT", rs.getString("FT20_AMT"));
					subObject.put("FT40_AMT", rs.getString("FT40_AMT"));
					jsonArray.add(subObject);

				}

				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));
					subObject.put("DR_LOC_AMT8", rs.getString("DR_LOC_AMT8"));
					subObject.put("DR_LOC_AMT9", rs.getString("DR_LOC_AMT9"));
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
		} else if (V_TYPE.equals("M_FT")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DTL_CD", rs.getString("DTL_CD"));
					subObject.put("DTL_NM", rs.getString("DTL_NM"));
					subObject.put("FT20_AMT", rs.getString("FT20_AMT"));
					subObject.put("FT40_AMT", rs.getString("FT40_AMT"));
					jsonArray.add(subObject);

				}

				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));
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
		} 
			/*}  else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", rs.getString("DR_LOC_AMT1"));
					subObject.put("DR_LOC_AMT2", rs.getString("DR_LOC_AMT2"));
					subObject.put("DR_LOC_AMT3", rs.getString("DR_LOC_AMT3"));
					subObject.put("DR_LOC_AMT4", rs.getString("DR_LOC_AMT4"));
					subObject.put("DR_LOC_AMT5", rs.getString("DR_LOC_AMT5"));
					subObject.put("DR_LOC_AMT6", rs.getString("DR_LOC_AMT6"));
					subObject.put("DR_LOC_AMT7", rs.getString("DR_LOC_AMT7"));
					jsonArray.add(subObject);

				}

				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} */
		
		
		
		/* else if (V_TYPE.equals("REPT")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				HashMap<String,String> ft40 = new HashMap<String,String>(){{
				    put("00146","0");
				    put("00452","0");
				    put("00879","0");
				    put("01724","0");
				    put("02265","0");
				    put("02915","0");
				    put("02982","0");
				    put("03372","0");
				    put("03403","0");
				    put("05111","0");
				    put("07700","0");
				    put("0","0");
				}};
				HashMap<String,String> ft20 = new HashMap<String,String>(){{
				    put("00146","0");
				    put("00452","0");
				    put("00879","0");
				    put("01724","0");
				    put("02265","0");
				    put("02915","0");
				    put("02982","0");
				    put("03372","0");
				    put("03403","0");
				    put("05111","0");
				    put("07700","0");
				    put("0","0");
				}};
				HashMap<String,String> amt = new HashMap<String,String>(){{
				    put("00146","0");
				    put("00452","0");
				    put("00879","0");
				    put("01724","0");
				    put("02265","0");
				    put("02915","0");
				    put("02982","0");
				    put("03372","0");
				    put("03403","0");
				    put("05111","0");
				    put("07700","0");
				    put("0","0");
				}};
				HashMap<String,String> bp_nm = new HashMap<String,String>(){{
				    put("00146","동양");
				    put("00452","서도상선");
				    put("00879","경일");
				    put("01724","쟈스");
				    put("02265","유아이");
				    put("02915","일양");
				    put("02982","하트로트");
				    put("03372","CJ");
				    put("03403","도암글로벌");
				    put("05111","동진");
				    put("07700","아이로지스");
				    put("0","기타");
				}};
				
				double tot_amt = 0;
				double tot_ft20 = 0;
				double tot_ft40 = 0;
				
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "P");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					amt.put(rs.getString("BP_CD"),rs.getString("DR_LOC_AMT"));
					tot_amt = tot_amt + Double.parseDouble(rs.getString("DR_LOC_AMT"));
				}
				
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, V_FROM_DT);//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(6);
				
				while (rs.next()) {
					ft40.put(rs.getString("BP_CD"),rs.getString("FT40_AMT"));
					ft20.put(rs.getString("BP_CD"),rs.getString("FT20_AMT"));
					tot_ft20 = tot_ft20 + Double.parseDouble(rs.getString("FT20_AMT"));
					tot_ft40 = tot_ft40 + Double.parseDouble(rs.getString("FT40_AMT"));
				}
				
				for(String i : bp_nm.keySet()){ //저장된 key값 확인
					if (!ft20.get(i).equals("0") || !ft40.get(i).equals("0") || !amt.get(i).equals("0")) {
						subObject = new JSONObject();
						subObject.put("S_TYPE", "수출");
						subObject.put("BP_CD", i);
						subObject.put("BP_NM", bp_nm.get(i));
						subObject.put("FT20_AMT", ft20.get(i));
						subObject.put("FT40_AMT", ft40.get(i));
						subObject.put("DR_LOC_AMT", amt.get(i));
						subObject.put("S_RATE", String.format("%d",Math.round(Double.parseDouble(amt.get(i))/tot_amt * 100)) + "%");
						subObject.put("TOT_RATE", String.format("%d",Math.round(Double.parseDouble(amt.get(i))/tot_amt * 100)) + "%");
						jsonArray.add(subObject);
					}
				}
				
				subObject = new JSONObject();
				subObject.put("S_TYPE", "수출");
				subObject.put("BP_CD", "수출 소계");
				subObject.put("BP_NM", "수출 소계");
				subObject.put("FT20_AMT", Double.toString(tot_ft20));
				subObject.put("FT40_AMT", Double.toString(tot_ft40));
				subObject.put("DR_LOC_AMT", Double.toString(tot_amt));
				subObject.put("S_RATE", "100%");
				subObject.put("TOT_RATE", "100%");
				jsonArray.add(subObject);
				
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			}
		} */
		else if (V_TYPE.equals("FORW")) {
			if (V_CLASS.equals("NUM") || V_CLASS.equals("YEAR_AVG")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "W");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);
	
				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("DR_LOC_AMT", rs.getString("DR_LOC_AMT"));
					
					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
	
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
				
			} else if (V_CLASS.equals("CHART") || V_CLASS.equals("YEAR_AVG_CHART")) {
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "W");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("GL_DT", rs.getString("GL_DT"));
					subObject.put("DR_LOC_AMT1", Double.parseDouble(rs.getString("DR_LOC_AMT1")) > 0 ? rs.getString("DR_LOC_AMT1") : null);
					subObject.put("DR_LOC_AMT2", Double.parseDouble(rs.getString("DR_LOC_AMT2")) > 0 ? rs.getString("DR_LOC_AMT2") : null);
					subObject.put("DR_LOC_AMT3", Double.parseDouble(rs.getString("DR_LOC_AMT3")) > 0 ? rs.getString("DR_LOC_AMT3") : null);
					subObject.put("DR_LOC_AMT4", Double.parseDouble(rs.getString("DR_LOC_AMT4")) > 0 ? rs.getString("DR_LOC_AMT4") : null);
					subObject.put("DR_LOC_AMT5", Double.parseDouble(rs.getString("DR_LOC_AMT5")) > 0 ? rs.getString("DR_LOC_AMT5") : null);
					subObject.put("DR_LOC_AMT6", Double.parseDouble(rs.getString("DR_LOC_AMT6")) > 0 ? rs.getString("DR_LOC_AMT6") : null);
					subObject.put("DR_LOC_AMT7", Double.parseDouble(rs.getString("DR_LOC_AMT7")) > 0 ? rs.getString("DR_LOC_AMT7") : null);
					subObject.put("DR_LOC_AMT8", Double.parseDouble(rs.getString("DR_LOC_AMT8")) > 0 ? rs.getString("DR_LOC_AMT8") : null);
					subObject.put("DR_LOC_AMT9", Double.parseDouble(rs.getString("DR_LOC_AMT9")) > 0 ? rs.getString("DR_LOC_AMT9") : null);
					subObject.put("DR_LOC_AMT10", Double.parseDouble(rs.getString("DR_LOC_AMT10")) > 0 ? rs.getString("DR_LOC_AMT10") : null);
					subObject.put("DR_LOC_AMT11", Double.parseDouble(rs.getString("DR_LOC_AMT11")) > 0 ? rs.getString("DR_LOC_AMT11") : null);
					subObject.put("DR_LOC_AMT12", Double.parseDouble(rs.getString("DR_LOC_AMT12")) > 0 ? rs.getString("DR_LOC_AMT12") : null);
					subObject.put("DR_LOC_AMT13", Double.parseDouble(rs.getString("DR_LOC_AMT13")) > 0 ? rs.getString("DR_LOC_AMT13") : null);
					subObject.put("DR_LOC_AMT14", Double.parseDouble(rs.getString("DR_LOC_AMT14")) > 0 ? rs.getString("DR_LOC_AMT14") : null);
					subObject.put("DR_LOC_AMT15", Double.parseDouble(rs.getString("DR_LOC_AMT15")) > 0 ? rs.getString("DR_LOC_AMT15") : null);

					jsonArray.add(subObject);
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				ArrayList<String> TEMP_BP_NM_ARR = new ArrayList<>(Arrays.asList("동양","서도상선","경일","쟈스","유아이","일양","하트로트","글로비스","CJ","도암글로벌","동진","아이로지스","제이비지","현대네비스","기타"));
				ArrayList<String> BP_NM_ARR = new ArrayList<>();
				ArrayList<String> GL_DT_ARR = new ArrayList<>();
				ArrayList<String> DR_LOC_AMT_ARR = new ArrayList<>();
				ArrayList<String> E_DR_LOC_AMT_ARR = new ArrayList<>();
				
				e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
				e_cs.setString(1, "W");
				e_cs.setString(2, V_CLASS);
				e_cs.setString(3, V_FROM_DT);
				e_cs.setString(4, V_TO_DT);

				rs = e_cs.executeQuery();
				
				while (rs.next()) {
					BP_NM_ARR.add(rs.getString("BP_NM"));
					GL_DT_ARR.add(rs.getString("GL_DT"));
					DR_LOC_AMT_ARR.add(rs.getString("DR_LOC_AMT"));
					E_DR_LOC_AMT_ARR.add(rs.getString("E_DR_LOC_AMT"));
				}
				
				if (BP_NM_ARR.size() > 0) {
					for (int i = 0; i < TEMP_BP_NM_ARR.size(); ++i) {
						if (BP_NM_ARR.contains(TEMP_BP_NM_ARR.get(i))) {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("DR_LOC_AMT", DR_LOC_AMT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("E_DR_LOC_AMT", E_DR_LOC_AMT_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
							subObject.put("BP_NM", BP_NM_ARR.get(BP_NM_ARR.indexOf(TEMP_BP_NM_ARR.get(i))));
		
							jsonArray.add(subObject);
						} else {
							subObject = new JSONObject();
							subObject.put("GL_DT", GL_DT_ARR.get(0));
							subObject.put("DR_LOC_AMT", "0");
							subObject.put("E_DR_LOC_AMT", "0");
							subObject.put("BP_NM", TEMP_BP_NM_ARR.get(i));
		
							jsonArray.add(subObject);
						}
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
		} else if (V_TYPE.equals("TOTAL")) {
				cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CLASS);//V_CLASS
				cs.setString(4, "");//V_FROM_DT
				cs.setString(5, V_TO_DT);//V_TO_DT
				cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
	
				rs = (ResultSet) cs.getObject(6);
				while (rs.next()) {
					if (V_CLASS.equals("NUM") || V_CLASS.equals("CHART")) {
						subObject = new JSONObject();
						subObject.put("YYYYMM", rs.getString("YYYYMM"));
						subObject.put("DIV", rs.getString("DIV"));
						subObject.put("DTL", rs.getString("DTL"));
						subObject.put("IMPORT", rs.getString("IMPORT"));
						subObject.put("EXPORT", rs.getString("EXPORT"));
						subObject.put("LOC", rs.getString("LOC"));
						jsonArray.add(subObject);
					} else if (V_CLASS.equals("PIE")) {
						subObject = new JSONObject();
						subObject.put("YYYYMM", rs.getString("YYYYMM"));
						subObject.put("DIV", rs.getString("DIV"));
						subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
						subObject.put("RATE", rs.getString("RATE"));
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
		} else if (V_TYPE.equals("S_PO_CHARGE") || V_TYPE.equals("S_PO_CHARGE1") || V_TYPE.equals("S_PO_CHARGE2")) {
			cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_CLASS);//V_CLASS
			cs.setString(4, V_FROM_DT);//V_FROM_DT
			cs.setString(5, V_TO_DT);//V_TO_DT
			cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(6);
			while (rs.next()) {
				if(V_TYPE.equals("S_PO_CHARGE")){
					subObject = new JSONObject();
					subObject.put("TYPE_NM", rs.getString("TYPE_NM"));
					subObject.put("M1", rs.getString("M1"));
					subObject.put("M2", rs.getString("M2"));
					subObject.put("M3", rs.getString("M3"));
					subObject.put("M4", rs.getString("M4"));
					subObject.put("M5", rs.getString("M5"));
					subObject.put("M6", rs.getString("M6"));
					subObject.put("M7", rs.getString("M7"));
					subObject.put("M8", rs.getString("M8"));
					subObject.put("M9", rs.getString("M9"));
					subObject.put("M10", rs.getString("M10"));
					subObject.put("M11", rs.getString("M11"));
					subObject.put("M12", rs.getString("M12"));
					subObject.put("M1_AMT", rs.getString("M1_AMT"));
					subObject.put("M2_AMT", rs.getString("M2_AMT"));
					subObject.put("M3_AMT", rs.getString("M3_AMT"));
					subObject.put("M4_AMT", rs.getString("M4_AMT"));
					subObject.put("M5_AMT", rs.getString("M5_AMT"));
					subObject.put("M6_AMT", rs.getString("M6_AMT"));
					subObject.put("M7_AMT", rs.getString("M7_AMT"));
					subObject.put("M8_AMT", rs.getString("M8_AMT"));
					subObject.put("M9_AMT", rs.getString("M9_AMT"));
					subObject.put("M10_AMT", rs.getString("M10_AMT"));
					subObject.put("M11_AMT", rs.getString("M11_AMT"));
					subObject.put("M12_AMT", rs.getString("M12_AMT"));
					jsonArray.add(subObject);
				} else if(V_TYPE.equals("S_PO_CHARGE1")){
					subObject = new JSONObject();
					subObject.put("YYYYMM", rs.getString("YYYYMM"));
					subObject.put("SPC21_AMT", rs.getString("SPC21_AMT"));
					subObject.put("SPC22_AMT", rs.getString("SPC22_AMT"));
					subObject.put("SPC36_AMT", rs.getString("SPC36_AMT"));
					subObject.put("SPC55_AMT", rs.getString("SPC55_AMT"));
					subObject.put("SPC98_AMT", rs.getString("SPC98_AMT"));
					subObject.put("TOT_AMT", rs.getString("TOT_AMT"));
					jsonArray.add(subObject);
				} else if(V_TYPE.equals("S_PO_CHARGE2")){
					subObject = new JSONObject();
					subObject.put("YYYYMM", rs.getString("YYYYMM"));
					subObject.put("TYPE_NM1", rs.getString("TYPE_NM1"));
					subObject.put("TYPE_NM2", rs.getString("TYPE_NM2"));
					subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
					subObject.put("INBOARD_DT", rs.getString("INBOARD_DT"));
					subObject.put("FREE_DT", rs.getString("FREE_DT"));
					subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
					subObject.put("OVER_DAY", rs.getString("OVER_DAY"));
					subObject.put("SPC_AMT", rs.getString("SPC_AMT"));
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
		} else if (V_TYPE.equals("S_TRAN_COST") || V_TYPE.equals("S_TRAN_COST1") || V_TYPE.equals("S_TRAN_COST2") || V_TYPE.equals("S_TRAN_COST3")) {
			cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_CLASS);//V_CLASS
			cs.setString(4, V_FROM_DT);//V_FROM_DT
			cs.setString(5, V_TO_DT);//V_TO_DT
			cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(6);
			while (rs.next()) {
				if(V_TYPE.equals("S_TRAN_COST")){
					subObject = new JSONObject();
					subObject.put("TYPE_NM", rs.getString("TYPE_NM"));
					subObject.put("M1", rs.getString("M1"));
					subObject.put("M2", rs.getString("M2"));
					subObject.put("M3", rs.getString("M3"));
					subObject.put("M4", rs.getString("M4"));
					subObject.put("M5", rs.getString("M5"));
					subObject.put("M6", rs.getString("M6"));
					subObject.put("M7", rs.getString("M7"));
					subObject.put("M8", rs.getString("M8"));
					subObject.put("M9", rs.getString("M9"));
					subObject.put("M10", rs.getString("M10"));
					subObject.put("M11", rs.getString("M11"));
					subObject.put("M12", rs.getString("M12"));
					subObject.put("M1_AMT", rs.getString("M1_AMT"));
					subObject.put("M2_AMT", rs.getString("M2_AMT"));
					subObject.put("M3_AMT", rs.getString("M3_AMT"));
					subObject.put("M4_AMT", rs.getString("M4_AMT"));
					subObject.put("M5_AMT", rs.getString("M5_AMT"));
					subObject.put("M6_AMT", rs.getString("M6_AMT"));
					subObject.put("M7_AMT", rs.getString("M7_AMT"));
					subObject.put("M8_AMT", rs.getString("M8_AMT"));
					subObject.put("M9_AMT", rs.getString("M9_AMT"));
					subObject.put("M10_AMT", rs.getString("M10_AMT"));
					subObject.put("M11_AMT", rs.getString("M11_AMT"));
					subObject.put("M12_AMT", rs.getString("M12_AMT"));
					jsonArray.add(subObject);
				} else if(V_TYPE.equals("S_TRAN_COST1")){
					subObject = new JSONObject();
					subObject.put("YYYYMM", rs.getString("YYYYMM"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("QTY", rs.getString("QTY"));
					subObject.put("TRANS_AMT", rs.getString("TRANS_AMT"));
					subObject.put("TON_AMT", rs.getString("TON_AMT"));
					jsonArray.add(subObject);
				} else if(V_TYPE.equals("S_TRAN_COST2")){
					subObject = new JSONObject();
					subObject.put("YYYYMM", rs.getString("YYYYMM"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("CAR_TYPE", rs.getString("CAR_TYPE"));
					subObject.put("CNT", rs.getString("CNT"));
					subObject.put("TRANS_AMT", rs.getString("TRANS_AMT"));
					jsonArray.add(subObject);
				} else if(V_TYPE.equals("S_TRAN_COST3")){
					subObject = new JSONObject();
					subObject.put("YYYYMM", rs.getString("YYYYMM"));
					subObject.put("LOCATION", rs.getString("LOCATION"));
					subObject.put("CAR_TYPE", rs.getString("CAR_TYPE"));
					subObject.put("CNT", rs.getString("CNT"));
					subObject.put("TRANS_AMT", rs.getString("TRANS_AMT"));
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


