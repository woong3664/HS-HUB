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
		String V_DN_DT_FR = request.getParameter("V_DN_DT_FR") == null ? "" : request.getParameter("V_DN_DT_FR").toUpperCase().substring(0, 10);
		String V_DN_DT_TO = request.getParameter("V_DN_DT_TO") == null ? "" : request.getParameter("V_DN_DT_TO").toUpperCase().substring(0, 10);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_M_IV_MB_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT_FR);//V_DN_DT_FR
			cs.setString(4, V_DN_DT_TO);//V_DN_DT_TO 
			cs.setString(5, V_BP_CD);//V_BP_CD 
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_TMP
			cs.setString(9, "");//V_TMP1 
			cs.setString(10, "");//V_TMP2 
			cs.setString(11, "");//V_TMP3
			cs.setString(12, "");//V_TMP4
			cs.setString(13, "");//V_TMP5
			cs.setString(14, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("MM", rs.getString("MM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("IV_DOC_PRC", rs.getString("IV_DOC_PRC"));
				subObject.put("IV_LOC_PRC", rs.getString("IV_LOC_PRC"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("ST_MARGIN", rs.getString("ST_MARGIN"));
				subObject.put("SALES_DOC_PRC", rs.getString("SALES_DOC_PRC"));
				subObject.put("SALES_LOC_PRC", rs.getString("SALES_LOC_PRC"));
				subObject.put("MARGIN", rs.getString("MARGIN"));
				subObject.put("PROFIT_RT", rs.getString("PROFIT_RT"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("BILL_AMT", rs.getString("BILL_AMT"));
				subObject.put("BILL_PROFIT_AMT", rs.getString("BILL_PROFIT_AMT"));
				subObject.put("BILL_PROFIT_RT", rs.getString("BILL_PROFIT_RT"));
				subObject.put("AVG_CODE", rs.getString("AVG_CODE"));
				subObject.put("AVG_PRC", rs.getString("AVG_PRC"));
				subObject.put("AVG_BILL_AMT", rs.getString("AVG_BILL_AMT"));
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
			cs = conn.prepareCall("call USP_003_M_IV_MB_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT_FR);//V_DN_DT_FR
			cs.setString(4, V_DN_DT_TO);//V_DN_DT_TO 
			cs.setString(5, V_BP_CD);//V_BP_CD 
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_TMP
			cs.setString(9, "");//V_TMP1 
			cs.setString(10, "");//V_TMP2 
			cs.setString(11, "");//V_TMP3
			cs.setString(12, "");//V_TMP4
			cs.setString(13, "");//V_TMP5
			cs.setString(14, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(15);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("YYYY", rs.getString("YYYY"));
					subObject.put("MM", rs.getString("MM"));
					subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
					subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
					subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
					subObject.put("IV_LOC_PRC", rs.getString("IV_LOC_PRC"));
					subObject.put("BILL_LOC_PRC", rs.getString("BILL_LOC_PRC"));
					subObject.put("MARGIN", rs.getString("MARGIN"));
					subObject.put("PROFIT_RT", rs.getString("PROFIT_RT"));
					subObject.put("REMARK", rs.getString("REMARK"));
					subObject.put("AVG_CODE", rs.getString("AVG_CODE"));
					subObject.put("ORI_PRC", rs.getString("ORI_PRC"));
					subObject.put("ORI_MB_RT", rs.getString("ORI_MB_RT"));
					subObject.put("ORI_APPLY_PRC", rs.getString("ORI_APPLY_PRC"));
					subObject.put("BIND_PRC", rs.getString("BIND_PRC"));
					subObject.put("BIND_MB_RT", rs.getString("BIND_MB_RT"));
					subObject.put("BIND_APPLY_PRC", rs.getString("BIND_APPLY_PRC"));
					subObject.put("ETC_PRC", rs.getString("ETC_PRC"));
					subObject.put("PROC_PRC", rs.getString("PROC_PRC"));
					subObject.put("PROC_MOD_PRC", rs.getString("PROC_MOD_PRC"));
					subObject.put("PRODUCT_PRC", rs.getString("PRODUCT_PRC"));
					subObject.put("IV_PRC", rs.getString("IV_PRC"));
					subObject.put("DIFF_PRC", rs.getString("DIFF_PRC"));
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
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_YYYY = hashMap.get("YYYY") == null ? "" : hashMap.get("YYYY").toString();
					String V_MM = hashMap.get("MM") == null ? "" : hashMap.get("MM").toString();
					String V_SALES_LOC_PRC = hashMap.get("SALES_LOC_PRC") == null ? "" : hashMap.get("SALES_LOC_PRC").toString();

					cs = conn.prepareCall("call USP_003_M_IV_MB_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_DN_DT_FR
					cs.setString(4, "");//V_DN_DT_TO 
					cs.setString(5, V_BP_CD);//V_BP_CD 
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, V_YYYY);//V_YYYY
					cs.setString(9, V_MM);//V_MM 
					cs.setString(10, V_SALES_LOC_PRC);//V_SALES_LOC_PRC 
					cs.setString(11, "");//V_TMP3
					cs.setString(12, "");//V_TMP4
					cs.setString(13, "");//V_TMP5
					cs.setString(14, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_YYYY = jsondata.get("YYYY") == null ? "" : jsondata.get("YYYY").toString();
				String V_MM = jsondata.get("MM") == null ? "" : jsondata.get("MM").toString();
				String V_SALES_LOC_PRC = jsondata.get("SALES_LOC_PRC") == null ? "" : jsondata.get("SALES_LOC_PRC").toString();

				cs = conn.prepareCall("call USP_003_M_IV_MB_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_DN_DT_FR
				cs.setString(4, "");//V_DN_DT_TO 
				cs.setString(5, V_BP_CD);//V_BP_CD 
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, V_YYYY);//V_YYYY
				cs.setString(9, V_MM);//V_MM 
				cs.setString(10, V_SALES_LOC_PRC);//V_SALES_LOC_PRC 
				cs.setString(11, "");//V_TMP3
				cs.setString(12, "");//V_TMP4
				cs.setString(13, "");//V_TMP5
				cs.setString(14, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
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


