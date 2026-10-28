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
<%@ include file="/HSPF01/common/DB_Connection_ERP.jsp"%>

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
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").toUpperCase();
		String V_SYS_TYPE = request.getParameter("V_SYS_TYPE") == null ? "" : request.getParameter("V_SYS_TYPE").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_I_TRAN_COST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_SEQ
			cs.setString(5, "");//V_BP_CD
			cs.setString(6, V_SYS_TYPE);//V_SYS_TYPE
			cs.setString(7, "");//V_LOAD_PLACE
			cs.setString(8, "");//V_DISCHARGE_PLACE
			cs.setString(9, "");//V_CAR_TYPE
			cs.setString(10, "");//V_TRANS_AMT
			cs.setString(11, "");//V_LOCATION
			cs.setString(12, "");//V_TMP1
			cs.setString(13, "");//V_TMP2
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
// 				subObject.put("SYS_TYPE", rs.getString("SYS_TYPE"));
				subObject.put("LOAD_PLACE", rs.getString("LOAD_PLACE"));
				subObject.put("DISCHARGE_PLACE", rs.getString("DISCHARGE_PLACE"));
				subObject.put("LOCATION", rs.getString("LOCATION"));
				subObject.put("CAR_TYPE", rs.getString("CAR_TYPE"));
				subObject.put("TRANS_AMT", rs.getString("TRANS_AMT"));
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
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString().replace("-", "");
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					String V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
// 					String V_SYS_TYPE = hashMap.get("SYS_TYPE") == null ? "" : hashMap.get("SYS_TYPE").toString();
					String V_LOAD_PLACE = hashMap.get("LOAD_PLACE") == null ? "" : hashMap.get("LOAD_PLACE").toString();
					String V_DISCHARGE_PLACE = hashMap.get("DISCHARGE_PLACE") == null ? "" : hashMap.get("DISCHARGE_PLACE").toString();
					String V_LOCATION = hashMap.get("LOCATION") == null ? "" : hashMap.get("LOCATION").toString();
					String V_CAR_TYPE = hashMap.get("CAR_TYPE") == null ? "" : hashMap.get("CAR_TYPE").toString();
					String V_TRANS_AMT = hashMap.get("TRANS_AMT") == null ? "" : hashMap.get("TRANS_AMT").toString();
					
					cs = conn.prepareCall("call USP_003_I_TRAN_COST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_SEQ);//V_SEQ
					cs.setString(5, V_BP_CD);//V_BP_CD
					cs.setString(6, V_SYS_TYPE);//V_SYS_TYPE
					cs.setString(7, V_LOAD_PLACE);//V_LOAD_PLACE
					cs.setString(8, V_DISCHARGE_PLACE);//V_DISCHARGE_PLACE
					cs.setString(9, V_CAR_TYPE);//V_CAR_TYPE
					cs.setString(10, V_TRANS_AMT);//V_TRANS_AMT
					cs.setString(11, V_LOCATION);//V_LOCATION
					cs.setString(12, "");//V_TMP1
					cs.setString(13, "");//V_TMP2
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString().replace("-", "");
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
// 				String V_SYS_TYPE = jsondata.get("SYS_TYPE") == null ? "" : jsondata.get("SYS_TYPE").toString();
				String V_LOAD_PLACE = jsondata.get("LOAD_PLACE") == null ? "" : jsondata.get("LOAD_PLACE").toString();
				String V_DISCHARGE_PLACE = jsondata.get("DISCHARGE_PLACE") == null ? "" : jsondata.get("DISCHARGE_PLACE").toString();
				String V_LOCATION = jsondata.get("LOCATION") == null ? "" : jsondata.get("LOCATION").toString();
				String V_CAR_TYPE = jsondata.get("CAR_TYPE") == null ? "" : jsondata.get("CAR_TYPE").toString();
				String V_TRANS_AMT = jsondata.get("TRANS_AMT") == null ? "" : jsondata.get("TRANS_AMT").toString();
				
				cs = conn.prepareCall("call USP_003_I_TRAN_COST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_SEQ);//V_SEQ
				cs.setString(5, V_BP_CD);//V_BP_CD
				cs.setString(6, V_SYS_TYPE);//V_SYS_TYPE
				cs.setString(7, V_LOAD_PLACE);//V_LOAD_PLACE
				cs.setString(8, V_DISCHARGE_PLACE);//V_DISCHARGE_PLACE
				cs.setString(9, V_CAR_TYPE);//V_CAR_TYPE
				cs.setString(10, V_TRANS_AMT);//V_TRANS_AMT
				cs.setString(11, V_LOCATION);//V_LOCATION
				cs.setString(12, "");//V_TMP1
				cs.setString(13, "");//V_TMP2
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

<%!
	void callProcedure(CallableStatement cs, CallableStatement e_cs, ResultSet e_rs, String V_COMP_ID, String V_SL_CD, String V_DT_FR, String V_DT_TO, String V_USR_ID) throws Exception
	{
		String rInOutType = "";
		String rStockDt = "";
		String rItemCd = "";
		String rInQty = "";
		
		e_cs.setString(1, "HSCORP");
		e_cs.setString(2, V_SL_CD);
		e_cs.setString(3, V_DT_FR);
		e_cs.setString(4, V_DT_TO);
		e_rs = e_cs.executeQuery();
		
		while (e_rs.next()) {
			rInOutType = e_rs.getString("INOUT_TYPE");
			rStockDt = e_rs.getString("STOCK_DT");
			rItemCd = e_rs.getString("ITEM_CD");
			rInQty = e_rs.getString("IN_QT");
			
			if(!rInOutType.equals("411")){
// 				cs = conn.prepareCall("call USP_003_M_IMP_CHK_GR_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, "LINK_INS");//V_TYPE
				cs.setString(3, "");//V_UPLOAD_NO
				cs.setString(4, rStockDt);//V_YYYYMMDD
				cs.setString(5, rItemCd);//V_ITEM_CD
				cs.setString(6, rInQty);//V_QTY
				cs.setString(7, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(9, "");//V_BP_CD
				cs.setString(10, "");//V_DT_FR
				cs.setString(11, V_DT_TO);//V_DT_TO
				cs.executeQuery();
			}
		}
	}
%>

