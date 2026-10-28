<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="org.json.simple.parser.JSONParser"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.sql.*"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.Enumeration"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.TreeMap"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	
	try {
		String V_TYPE = request.getParameter("V_TYPE").toUpperCase();
		String V_COMP_ID = "HSMI";
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO");
		String V_PO_DT = request.getParameter("V_PO_DT") == null || request.getParameter("V_PO_DT").equals("") ? "" : request.getParameter("V_PO_DT").substring(0, 10);
		String V_PO_DOC_NO = request.getParameter("V_PO_DOC_NO") == null ? "" : request.getParameter("V_PO_DOC_NO").toUpperCase();
		String V_PO_DT_FR = request.getParameter("V_PO_DT_FR") == null || request.getParameter("V_PO_DT_FR").equals("") ? "" : request.getParameter("V_PO_DT_FR").substring(0, 10);
		String V_PO_DT_TO = request.getParameter("V_PO_DT_TO") == null || request.getParameter("V_PO_DT_TO").equals("") ? "" : request.getParameter("V_PO_DT_TO").substring(0, 10);
		String V_SHIP_MON = request.getParameter("V_SHIP_MON") == null || request.getParameter("V_SHIP_MON").equals("") ? "" : request.getParameter("V_SHIP_MON").replaceAll("-","").substring(0, 6);
		
		if (V_TYPE.equals("SH")) {
			cs = conn.prepareCall("call USP_003_M_HSMI_PO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_PO_NO); //V_PO_NO
			cs.setString(4, ""); //V_PO_SEQ
			cs.setString(5, ""); //V_PO_DOC_NO
			cs.setString(6, ""); //V_PO_DT
			cs.setString(7, ""); //V_SHIP_MON
			cs.setString(8, ""); //V_ITEM_CD
			cs.setString(9, ""); //V_REQ_QTY
			cs.setString(10, ""); //V_STK_QTY
			cs.setString(11, ""); //V_PIP_QTY
			cs.setString(12, ""); //V_TOT_QTY1
			cs.setString(13, ""); //V_CUR_STK_DAY
			cs.setString(14, ""); //V_WEEK_QTY1
			cs.setString(15, ""); //V_WEEK_QTY2
			cs.setString(16, ""); //V_WEEK_QTY3
			cs.setString(17, ""); //V_WEEK_QTY4
			cs.setString(18, ""); //V_TOT_QTY2
			cs.setString(19, ""); //V_STK_AFT_PLAN
			cs.setString(20, ""); //V_SRT_STATUS_MON
			cs.setString(21, ""); //V_AFT_STK_MANAGE
			cs.setString(22, ""); //V_PO_DT_FR
			cs.setString(23, ""); //V_PO_DT_TO
			cs.setString(24, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(25);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_DOC_NO", rs.getString("PO_DOC_NO"));
				subObject.put("PO_DT", rs.getString("PO_DT"));
				subObject.put("PO_CFM", rs.getString("PO_CFM"));
				subObject.put("SHIP_MON", rs.getString("SHIP_MON"));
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
			cs = conn.prepareCall("call USP_003_M_HSMI_PO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_PO_NO
			cs.setString(4, ""); //V_PO_SEQ
			cs.setString(5, V_PO_DOC_NO); //V_PO_DOC_NO
			cs.setString(6, ""); //V_PO_DT
			cs.setString(7, ""); //V_SHIP_MON
			cs.setString(8, ""); //V_ITEM_CD
			cs.setString(9, ""); //V_REQ_QTY
			cs.setString(10, ""); //V_STK_QTY
			cs.setString(11, ""); //V_PIP_QTY
			cs.setString(12, ""); //V_TOT_QTY1
			cs.setString(13, ""); //V_CUR_STK_DAY
			cs.setString(14, ""); //V_WEEK_QTY1
			cs.setString(15, ""); //V_WEEK_QTY2
			cs.setString(16, ""); //V_WEEK_QTY3
			cs.setString(17, ""); //V_WEEK_QTY4
			cs.setString(18, ""); //V_TOT_QTY2
			cs.setString(19, ""); //V_STK_AFT_PLAN
			cs.setString(20, ""); //V_SRT_STATUS_MON
			cs.setString(21, ""); //V_AFT_STK_MANAGE
			cs.setString(22, V_PO_DT_FR); //V_PO_DT_FR
			cs.setString(23, V_PO_DT_TO); //V_PO_DT_TO
			cs.setString(24, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(25);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_DOC_NO", rs.getString("PO_DOC_NO"));
				subObject.put("PO_DT", rs.getString("PO_DT"));
				subObject.put("PO_CFM", rs.getString("PO_CFM"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("SD")) {
			cs = conn.prepareCall("call USP_003_M_HSMI_PO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_PO_NO); //V_PO_NO
			cs.setString(4, ""); //V_PO_SEQ
			cs.setString(5, ""); //V_PO_DOC_NO
			cs.setString(6, ""); //V_PO_DT
			cs.setString(7, ""); //V_SHIP_MON
			cs.setString(8, ""); //V_ITEM_CD
			cs.setString(9, ""); //V_REQ_QTY
			cs.setString(10, ""); //V_STK_QTY
			cs.setString(11, ""); //V_PIP_QTY
			cs.setString(12, ""); //V_TOT_QTY1
			cs.setString(13, ""); //V_CUR_STK_DAY
			cs.setString(14, ""); //V_WEEK_QTY1
			cs.setString(15, ""); //V_WEEK_QTY2
			cs.setString(16, ""); //V_WEEK_QTY3
			cs.setString(17, ""); //V_WEEK_QTY4
			cs.setString(18, ""); //V_TOT_QTY2
			cs.setString(19, ""); //V_STK_AFT_PLAN
			cs.setString(20, ""); //V_SRT_STATUS_MON
			cs.setString(21, ""); //V_AFT_STK_MANAGE
			cs.setString(22, ""); //V_PO_DT_FR
			cs.setString(23, ""); //V_PO_DT_TO
			cs.setString(24, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(25);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("REQ_QTY", rs.getString("REQ_QTY"));
				subObject.put("STK_QTY", rs.getString("STK_QTY"));
				subObject.put("PIP_QTY", rs.getString("PIP_QTY"));
				subObject.put("TOT_QTY1", rs.getString("TOT_QTY1"));
				subObject.put("CUR_STK_DAY", rs.getString("CUR_STK_DAY"));
				subObject.put("WEEK_QTY1", rs.getString("WEEK_QTY1"));
				subObject.put("WEEK_QTY2", rs.getString("WEEK_QTY2"));
				subObject.put("WEEK_QTY3", rs.getString("WEEK_QTY3"));
				subObject.put("WEEK_QTY4", rs.getString("WEEK_QTY4"));
				subObject.put("TOT_QTY2", rs.getString("TOT_QTY2"));
				subObject.put("STK_AFT_PLAN", rs.getString("STK_AFT_PLAN"));
				subObject.put("SRT_STATUS_MON", rs.getString("SRT_STATUS_MON"));
				subObject.put("AFT_STK_MANAGE", rs.getString("AFT_STK_MANAGE"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("BP_ITEM_NM", rs.getString("BP_ITEM_NM"));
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
		//발주헤더저장/수정/발주확정/발주확정취소
		else if (V_TYPE.equals("IH") || V_TYPE.equals("UH") || V_TYPE.equals("CF") || V_TYPE.equals("DH")) {
			
			cs = conn.prepareCall("call USP_003_M_HSMI_PO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_PO_NO); //V_PO_NO
			cs.setString(4, ""); //V_PO_SEQ
			cs.setString(5, V_PO_DOC_NO); //V_PO_DOC_NO
			cs.setString(6, V_PO_DT); //V_PO_DT
			cs.setString(7, V_SHIP_MON); //V_SHIP_MON
			cs.setString(8, ""); //V_ITEM_CD
			cs.setString(9, ""); //V_REQ_QTY
			cs.setString(10, ""); //V_STK_QTY
			cs.setString(11, ""); //V_PIP_QTY
			cs.setString(12, ""); //V_TOT_QTY1
			cs.setString(13, ""); //V_CUR_STK_DAY
			cs.setString(14, ""); //V_WEEK_QTY1
			cs.setString(15, ""); //V_WEEK_QTY2
			cs.setString(16, ""); //V_WEEK_QTY3
			cs.setString(17, ""); //V_WEEK_QTY4
			cs.setString(18, ""); //V_TOT_QTY2
			cs.setString(19, ""); //V_STK_AFT_PLAN
			cs.setString(20, ""); //V_SRT_STATUS_MON
			cs.setString(21, ""); //V_AFT_STK_MANAGE
			cs.setString(22, ""); //V_PO_DT_FR
			cs.setString(23, ""); //V_PO_DT_TO
			cs.setString(24, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			String V_RESULT = "";
			
			//발주헤더 저장시만 수행
			if (V_TYPE.equals("IH") || V_TYPE.equals("CF")) {
				rs = (ResultSet) cs.getObject(25);
				while (rs.next()) {
					if (V_TYPE.equals("IH"))
						V_RESULT = rs.getString("PO_NO");
					if (V_TYPE.equals("CF"))
						V_RESULT = rs.getString("FLAG");
				}
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_RESULT);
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
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_PO_SEQ = hashMap.get("PO_SEQ") == null ? "" : hashMap.get("PO_SEQ").toString();
					String V_REQ_QTY = hashMap.get("REQ_QTY") == null ? "" : hashMap.get("REQ_QTY").toString();
					String V_STK_QTY = hashMap.get("STK_QTY") == null ? "" : hashMap.get("STK_QTY").toString();
					String V_PIP_QTY = hashMap.get("PIP_QTY") == null ? "" : hashMap.get("PIP_QTY").toString();
					String V_TOT_QTY1 = hashMap.get("TOT_QTY1") == null ? "" : hashMap.get("TOT_QTY1").toString();
					String V_CUR_STK_DAY = hashMap.get("CUR_STK_DAY") == null ? "" : hashMap.get("CUR_STK_DAY").toString();
					String V_WEEK_QTY1 = hashMap.get("WEEK_QTY1") == null ? "" : hashMap.get("WEEK_QTY1").toString();
					String V_WEEK_QTY2 = hashMap.get("WEEK_QTY2") == null ? "" : hashMap.get("WEEK_QTY2").toString();
					String V_WEEK_QTY3 = hashMap.get("WEEK_QTY3") == null ? "" : hashMap.get("WEEK_QTY3").toString();
					String V_WEEK_QTY4 = hashMap.get("WEEK_QTY4") == null ? "" : hashMap.get("WEEK_QTY4").toString();
					String V_TOT_QTY2 = hashMap.get("TOT_QTY2") == null ? "" : hashMap.get("TOT_QTY2").toString();
					String V_STK_AFT_PLAN = hashMap.get("STK_AFT_PLAN") == null ? "" : hashMap.get("STK_AFT_PLAN").toString();
					String V_SRT_STATUS_MON = hashMap.get("SRT_STATUS_MON") == null ? "" : hashMap.get("SRT_STATUS_MON").toString();
					String V_AFT_STK_MANAGE = hashMap.get("AFT_STK_MANAGE") == null ? "" : hashMap.get("AFT_STK_MANAGE").toString();
					
					cs = conn.prepareCall("call USP_003_M_HSMI_PO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID); //V_COMP_ID
					cs.setString(2, V_TYPE); //V_TYPE
					cs.setString(3, V_PO_NO); //V_PO_NO
					cs.setString(4, V_PO_SEQ); //V_PO_SEQ
					cs.setString(5, V_PO_DOC_NO); //V_PO_DOC_NO
					cs.setString(6, V_PO_DT); //V_PO_DT
					cs.setString(7, V_SHIP_MON); //V_SHIP_MON
					cs.setString(8, V_ITEM_CD); //V_ITEM_CD
					cs.setString(9, V_REQ_QTY); //V_REQ_QTY
					cs.setString(10, V_STK_QTY); //V_STK_QTY
					cs.setString(11, V_PIP_QTY); //V_PIP_QTY
					cs.setString(12, V_TOT_QTY1); //V_TOT_QTY1
					cs.setString(13, V_CUR_STK_DAY); //V_CUR_STK_DAY
					cs.setString(14, V_WEEK_QTY1); //V_WEEK_QTY1
					cs.setString(15, V_WEEK_QTY2); //V_WEEK_QTY2
					cs.setString(16, V_WEEK_QTY3); //V_WEEK_QTY3
					cs.setString(17, V_WEEK_QTY4); //V_WEEK_QTY4
					cs.setString(18, V_TOT_QTY2); //V_TOT_QTY2
					cs.setString(19, V_STK_AFT_PLAN); //V_STK_AFT_PLAN
					cs.setString(20, V_SRT_STATUS_MON); //V_SRT_STATUS_MON
					cs.setString(21, V_AFT_STK_MANAGE); //V_AFT_STK_MANAGE
					cs.setString(22, ""); //V_PO_DT_FR
					cs.setString(23, ""); //V_PO_DT_TO
					cs.setString(24, V_USR_ID); //V_USR_ID
					cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_PO_SEQ = jsondata.get("PO_SEQ") == null ? "" : jsondata.get("PO_SEQ").toString();
				String V_REQ_QTY = jsondata.get("REQ_QTY") == null ? "" : jsondata.get("REQ_QTY").toString();
				String V_STK_QTY = jsondata.get("STK_QTY") == null ? "" : jsondata.get("STK_QTY").toString();
				String V_PIP_QTY = jsondata.get("PIP_QTY") == null ? "" : jsondata.get("PIP_QTY").toString();
				String V_TOT_QTY1 = jsondata.get("TOT_QTY1") == null ? "" : jsondata.get("TOT_QTY1").toString();
				String V_CUR_STK_DAY = jsondata.get("CUR_STK_DAY") == null ? "" : jsondata.get("CUR_STK_DAY").toString();
				String V_WEEK_QTY1 = jsondata.get("WEEK_QTY1") == null ? "" : jsondata.get("WEEK_QTY1").toString();
				String V_WEEK_QTY2 = jsondata.get("WEEK_QTY2") == null ? "" : jsondata.get("WEEK_QTY2").toString();
				String V_WEEK_QTY3 = jsondata.get("WEEK_QTY3") == null ? "" : jsondata.get("WEEK_QTY3").toString();
				String V_WEEK_QTY4 = jsondata.get("WEEK_QTY4") == null ? "" : jsondata.get("WEEK_QTY4").toString();
				String V_TOT_QTY2 = jsondata.get("TOT_QTY2") == null ? "" : jsondata.get("TOT_QTY2").toString();
				String V_STK_AFT_PLAN = jsondata.get("STK_AFT_PLAN") == null ? "" : jsondata.get("STK_AFT_PLAN").toString();
				String V_SRT_STATUS_MON = jsondata.get("SRT_STATUS_MON") == null ? "" : jsondata.get("SRT_STATUS_MON").toString();
				String V_AFT_STK_MANAGE = jsondata.get("AFT_STK_MANAGE") == null ? "" : jsondata.get("AFT_STK_MANAGE").toString();
				
				cs = conn.prepareCall("call USP_003_M_HSMI_PO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID); //V_COMP_ID
				cs.setString(2, V_TYPE); //V_TYPE
				cs.setString(3, V_PO_NO); //V_PO_NO
				cs.setString(4, V_PO_SEQ); //V_PO_SEQ
				cs.setString(5, V_PO_DOC_NO); //V_PO_DOC_NO
				cs.setString(6, V_PO_DT); //V_PO_DT
				cs.setString(7, V_SHIP_MON); //V_SHIP_MON
				cs.setString(8, V_ITEM_CD); //V_ITEM_CD
				cs.setString(9, V_REQ_QTY); //V_REQ_QTY
				cs.setString(10, V_STK_QTY); //V_STK_QTY
				cs.setString(11, V_PIP_QTY); //V_PIP_QTY
				cs.setString(12, V_TOT_QTY1); //V_TOT_QTY1
				cs.setString(13, V_CUR_STK_DAY); //V_CUR_STK_DAY
				cs.setString(14, V_WEEK_QTY1); //V_WEEK_QTY1
				cs.setString(15, V_WEEK_QTY2); //V_WEEK_QTY2
				cs.setString(16, V_WEEK_QTY3); //V_WEEK_QTY3
				cs.setString(17, V_WEEK_QTY4); //V_WEEK_QTY4
				cs.setString(18, V_TOT_QTY2); //V_TOT_QTY2
				cs.setString(19, V_STK_AFT_PLAN); //V_STK_AFT_PLAN
				cs.setString(20, V_SRT_STATUS_MON); //V_SRT_STATUS_MON
				cs.setString(21, V_AFT_STK_MANAGE); //V_AFT_STK_MANAGE
				cs.setString(22, ""); //V_PO_DT_FR
				cs.setString(23, ""); //V_PO_DT_TO
				cs.setString(24, V_USR_ID); //V_USR_ID
				cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
		}

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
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

