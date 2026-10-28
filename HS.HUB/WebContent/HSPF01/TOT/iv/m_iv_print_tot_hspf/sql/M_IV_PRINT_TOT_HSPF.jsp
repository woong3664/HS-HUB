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
<%@page import="java.text.DateFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.util.Date"%>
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
		String V_IV_DT_FR = request.getParameter("V_IV_DT_FR") == null ? "" : request.getParameter("V_IV_DT_FR").toUpperCase().substring(0, 10);
		String V_IV_DT_TO = request.getParameter("V_IV_DT_TO") == null ? "" : request.getParameter("V_IV_DT_TO").toUpperCase().substring(0, 10);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_IV_TYPE = request.getParameter("V_IV_TYPE") == null ? "" : request.getParameter("V_IV_TYPE");
		String V_IV_PAY_METH = request.getParameter("V_IV_PAY_METH") == null ? "" : request.getParameter("V_IV_PAY_METH");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_USR_NM = request.getParameter("V_USR_NM") == null ? "" : request.getParameter("V_USR_NM").toUpperCase();
		
		if(V_IV_TYPE.equals("T")) V_IV_TYPE = "";
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_IV_PRINT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_IV_NO
			cs.setString(4, V_IV_DT_FR);//V_IV_DT_FR
			cs.setString(5, V_IV_DT_TO);//V_IV_DT_TO
			cs.setString(6, V_BP_CD);//V_BP_CD
			cs.setString(7, V_IV_TYPE);//V_IV_TYPE
			cs.setString(8, V_IV_PAY_METH);//V_IV_PAY_METH
			cs.setString(9, V_USR_NM);//V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(11, "");//V_REMARK2
			cs.setString(12, "");//V_BILL_LOC_AMT
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("IV_NO", rs.getString("IV_NO"));
				subObject.put("COST_CD", rs.getString("COST_CD"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IV_PAY_METH", rs.getString("IV_PAY_METH"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("IV_AMT", rs.getString("IV_AMT"));
				subObject.put("IV_LOC_AMT", rs.getString("IV_LOC_AMT"));
				subObject.put("VAT_AMT", rs.getString("VAT_AMT"));
				subObject.put("TOT_LOC_AMT", rs.getString("TOT_LOC_AMT"));
				subObject.put("BILL_LOC_AMT", rs.getString("BILL_LOC_AMT"));
				subObject.put("PAY_LOC_AMT", rs.getString("PAY_LOC_AMT"));
				subObject.put("PAY_DT", rs.getString("PAY_DT"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("INSRT_USR_ID", rs.getString("INSRT_USR_ID"));
				subObject.put("REMARK2", rs.getString("REMARK2"));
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
						V_IV_PAY_METH = hashMap.get("IV_PAY_METH") == null ? "" : hashMap.get("IV_PAY_METH").toString();
						String V_IV_NO = hashMap.get("IV_NO") == null ? "" : hashMap.get("IV_NO").toString();
			 			String V_REMARK2 = hashMap.get("REMARK2") == null ? "" : hashMap.get("REMARK2").toString();
			 			String V_BILL_LOC_AMT = hashMap.get("BILL_LOC_AMT") == null ? "" : hashMap.get("BILL_LOC_AMT").toString();

			 			cs = conn.prepareCall("call USP_003_M_IV_PRINT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID 		
						cs.setString(2, V_TYPE);//V_TYPE
						cs.setString(3, V_IV_NO);//V_IV_NO
						cs.setString(4, "");//V_IV_DT_FR
						cs.setString(5, "");//V_IV_DT_TO
						cs.setString(6, "");//V_BP_CD
						cs.setString(7, "");//V_IV_TYPE
						cs.setString(8, V_IV_PAY_METH);//V_IV_PAY_METH
						cs.setString(9, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(11, V_REMARK2);//V_REMARK2
						cs.setString(12, V_BILL_LOC_AMT);//V_BILL_LOC_AMT
						cs.executeQuery();
					}
				} else {
					JSONParser parser = new JSONParser();
					Object obj = parser.parse(jsonData);
					JSONObject jsondata = (JSONObject) obj;
					
					V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
					V_IV_PAY_METH = jsondata.get("IV_PAY_METH") == null ? "" : jsondata.get("IV_PAY_METH").toString();
					String V_IV_NO = jsondata.get("IV_NO") == null ? "" : jsondata.get("IV_NO").toString();
		 			String V_REMARK2 = jsondata.get("REMARK2") == null ? "" : jsondata.get("REMARK2").toString();
		 			String V_BILL_LOC_AMT = jsondata.get("BILL_LOC_AMT") == null ? "" : jsondata.get("BILL_LOC_AMT").toString();

		 			cs = conn.prepareCall("call USP_003_M_IV_PRINT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_IV_NO);//V_IV_NO
					cs.setString(4, "");//V_IV_DT_FR
					cs.setString(5, "");//V_IV_DT_TO
					cs.setString(6, "");//V_BP_CD
					cs.setString(7, "");//V_IV_TYPE
					cs.setString(8, V_IV_PAY_METH);//V_IV_PAY_METH
					cs.setString(9, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(11, V_REMARK2);//V_REMARK2
					cs.setString(12, V_BILL_LOC_AMT);//V_BILL_LOC_AMT
					cs.executeQuery();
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


