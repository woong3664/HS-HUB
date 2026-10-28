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
		String V_YYYYMMDD = request.getParameter("V_YYYYMMDD") == null ? "" : request.getParameter("V_YYYYMMDD").toUpperCase().substring(0, 10);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_DT_FR = request.getParameter("V_DT_FR") == null ? "" : request.getParameter("V_DT_FR").toUpperCase().substring(0, 10);
		String V_DT_TO = request.getParameter("V_DT_TO") == null ? "" : request.getParameter("V_DT_TO").toUpperCase().substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			V_YYYYMMDD = V_YYYYMMDD.replace("-", "");
			
			cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_ITEM_NM);//V_UPLOAD_NO
			cs.setString(4, V_YYYYMMDD);//V_YYYYMMDD
			cs.setString(5, V_ITEM_CD);//V_ITEM_CD
			cs.setString(6, "");//V_QTY
			cs.setString(7, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, V_BP_CD);//V_BP_CD
			cs.setString(10, V_DT_FR);//V_DT_FR
			cs.setString(11, V_DT_TO);//V_DT_TO
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("YYYYMMDD", rs.getString("YYYYMMDD"));
				subObject.put("ITEM_YN", rs.getString("ITEM_YN"));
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
			String V_UPLOAD_NO = "";
			V_YYYYMMDD = V_YYYYMMDD.replace("-", "");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
					V_YYYYMMDD = hashMap.get("YYYYMMDD") == null ? "" : hashMap.get("YYYYMMDD").toString().replace("-", "").substring(0, 8);
					
					if(V_TYPE.equals("I") && i==0){
						cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID 		
						cs.setString(2, "H");//V_TYPE
						cs.setString(3, "");//V_UPLOAD_NO
						cs.setString(4, V_YYYYMMDD);//V_YYYYMMDD
						cs.setString(5, "");//V_ITEM_CD
						cs.setString(6, "");//V_QTY
						cs.setString(7, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(9, V_BP_CD);//V_BP_CD
						cs.setString(10, "");//V_DT_FR
						cs.setString(11, "");//V_DT_TO
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(8);
						if (rs.next()) {
							V_UPLOAD_NO = rs.getString("res");
						}
					}

					cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_UPLOAD_NO);//V_UPLOAD_NO
					cs.setString(4, V_YYYYMMDD);//V_YYYYMMDD
					cs.setString(5, V_ITEM_CD);//V_ITEM_CD
					cs.setString(6, V_QTY);//V_QTY
					cs.setString(7, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(9, V_BP_CD);//V_BP_CD
					cs.setString(10, "");//V_DT_FR
					cs.setString(11, "");//V_DT_TO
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
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				V_YYYYMMDD = jsondata.get("YYYYMMDD") == null ? "" : jsondata.get("YYYYMMDD").toString().replace("-", "").substring(0, 8);
				
				if(V_TYPE.equals("I")){
					cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, "H");//V_TYPE
					cs.setString(3, "");//V_UPLOAD_NO
					cs.setString(4, V_YYYYMMDD);//V_YYYYMMDD
					cs.setString(5, "");//V_ITEM_CD
					cs.setString(6, "");//V_QTY
					cs.setString(7, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(9, V_BP_CD);//V_BP_CD
					cs.setString(10, "");//V_DT_FR
					cs.setString(11, "");//V_DT_TO
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(8);
					if (rs.next()) {
						V_UPLOAD_NO = rs.getString("res");
					}
				}

				cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_UPLOAD_NO);//V_UPLOAD_NO
				cs.setString(4, V_YYYYMMDD);//V_YYYYMMDD
				cs.setString(5, V_ITEM_CD);//V_ITEM_CD
				cs.setString(6, V_QTY);//V_QTY
				cs.setString(7, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(9, V_BP_CD);//V_BP_CD
				cs.setString(10, "");//V_DT_FR
				cs.setString(11, "");//V_DT_TO
				cs.executeQuery();

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			}

		} else if (V_TYPE.equals("FNS")) {
			String V_DATE = V_YYYYMMDD.replaceAll("-","");
			
			cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_UPLOAD_NO
			cs.setString(4, V_DATE);//V_YYYYMMDD
			cs.setString(5, "");//V_ITEM_CD
			cs.setString(6, "");//V_QTY
			cs.setString(7, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, V_BP_CD);//V_BP_CD
			cs.setString(10, "");//V_DT_FR
			cs.setString(11, "");//V_DT_TO
			cs.executeQuery();

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("CHK_DATE")) {
			DateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
			Calendar start = Calendar.getInstance();
			start.setTime(sdf.parse(V_YYYYMMDD));
			Calendar end = Calendar.getInstance();
			
			int workingDays = -1;
			while (!start.after(end)) {
			   int day = start.get(Calendar.DAY_OF_WEEK);
			   if (day != Calendar.SATURDAY && day != Calendar.SUNDAY) workingDays++;
			   start.add(Calendar.DATE, 1);
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(workingDays);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("LINK")) {
			String V_DT_FR2 = V_DT_FR.replace("-", "");
			String V_DT_TO2 = V_DT_TO.replace("-", "");
			
			cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, "LINK_DEL");//V_TYPE
			cs.setString(3, "");//V_UPLOAD_NO
			cs.setString(4, V_DT_TO2);//V_YYYYMMDD
			cs.setString(5, "");//V_ITEM_CD
			cs.setString(6, "");//V_QTY
			cs.setString(7, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, "");//V_BP_CD
			cs.setString(10, "");//V_DT_FR
			cs.setString(11, "");//V_DT_TO
			cs.executeQuery();
			
			e_cs = e_conn.prepareCall("{call CORP_WMS.WMS.dbo.sp_WMC050PR_UP_GRID(?,?,?,?)}");
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "A101", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W105", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W211", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W212", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W213", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W214", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W215", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W216", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure(cs, e_cs, e_rs, V_COMP_ID, "W217", V_DT_FR2, V_DT_TO2, V_USR_ID);
			
			e_cs = e_conn.prepareCall("{call CORP_WMS.WMS.dbo.sp_WMF030PR_TAB2(?,?,?,?)}");
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "A101", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W105", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W211", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W212", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W213", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W214", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W215", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W216", V_DT_FR2, V_DT_TO2, V_USR_ID);
			callProcedure2(cs, e_cs, e_rs, V_COMP_ID, "W217", V_DT_FR2, V_DT_TO2, V_USR_ID);
			
			cs = conn.prepareCall("call USP_003_M_IMP_CHK_DN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, "LINK");//V_TYPE
			cs.setString(3, "");//V_UPLOAD_NO
			cs.setString(4, V_DT_TO2);//V_YYYYMMDD
			cs.setString(5, "");//V_ITEM_CD
			cs.setString(6, "");//V_QTY
			cs.setString(7, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, "");//V_BP_CD
			cs.setString(10, V_DT_FR);//V_DT_FR
			cs.setString(11, V_DT_TO);//V_DT_TO
			cs.executeQuery();
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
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
			rInOutType = e_rs.getString("OUT_INOUT_TYPE");
			rStockDt = e_rs.getString("OUTSTOCK_DT");
			rItemCd = e_rs.getString("ITEM_CD");
			rInQty = e_rs.getString("OUT_QT");
			
			if(!rInOutType.equals("411") && !(rInOutType.equals("429") && V_SL_CD.substring(0,1).equals("W"))
					&& !(rInOutType.equals("429") && rItemCd.substring(0,1).equals("R"))){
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

	void callProcedure2(CallableStatement cs, CallableStatement e_cs, ResultSet e_rs, String V_COMP_ID, String V_SL_CD, String V_DT_FR, String V_DT_TO, String V_USR_ID) throws Exception
	{
		String rStockDt = "";
		String rItemCd = "";
		String rInQty = "";
		
		e_cs.setString(1, "HSCORP");
		e_cs.setString(2, V_SL_CD);
		e_cs.setString(3, V_DT_FR);
		e_cs.setString(4, V_DT_TO);
		e_rs = e_cs.executeQuery();
		
		while (e_rs.next()) {
			rStockDt = e_rs.getString("RTN_RCV_IN_DT");
			rItemCd = e_rs.getString("ITEM_CD");
			rInQty = e_rs.getString("RTN_RCV_QT");
			
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, "LINK_INS");//V_TYPE
			cs.setString(3, "");//V_UPLOAD_NO
			cs.setString(4, rStockDt);//V_YYYYMMDD
			cs.setString(5, rItemCd);//V_ITEM_CD
			cs.setString(6, "-"+rInQty);//V_QTY
			cs.setString(7, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, "");//V_BP_CD
			cs.setString(10, "");//V_DT_FR
			cs.setString(11, V_DT_TO);//V_DT_TO
			cs.executeQuery();	
		}
	}
%>


