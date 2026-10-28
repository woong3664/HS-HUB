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

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String sql = "";
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_QTY = request.getParameter("V_QTY") == null ? "" : request.getParameter("V_QTY").toUpperCase();
		String V_REGION = request.getParameter("V_REGION") == null ? "" : request.getParameter("V_REGION").toUpperCase();
		String V_KM = request.getParameter("V_KM") == null ? "" : request.getParameter("V_KM").toUpperCase();
		
		String V_SEQ = request.getParameter("V_SEQ") == null ? "" : request.getParameter("V_SEQ").toUpperCase();
		String V_VALID_DT_FR= (request.getParameter("V_VALID_DT_FR") == null || request.getParameter("V_VALID_DT_FR").equals("null") || request.getParameter("V_VALID_DT_FR").equals("")) ? "" : request.getParameter("V_VALID_DT_FR").toString().substring(0, 10);
		String V_VALID_DT_TO = (request.getParameter("V_VALID_DT_TO") == null || request.getParameter("V_VALID_DT_TO").equals("null") || request.getParameter("V_VALID_DT_TO").equals("")) ? "" : request.getParameter("V_VALID_DT_TO").toString().substring(0, 10);
		
		String V_YYYY = request.getParameter("V_YYYY") == null ? "" : request.getParameter("V_YYYY").toUpperCase();
		String V_QUT_SEQ = request.getParameter("V_QUT_SEQ") == null ? "" : request.getParameter("V_QUT_SEQ").toUpperCase();
		
		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_QTY);//V_QTY
			cs.setString(4, V_REGION);//V_REGION
			cs.setString(5, "");//V_KM
			cs.setString(6, "");//V_PARAM1
			cs.setString(7, "");//V_PARAM2
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CHG_AMT", rs.getString("CHG_AMT"));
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
			
			cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_QTY);//V_QTY
			cs.setString(4, "");//V_REGION
			cs.setString(5, V_KM);//V_KM
			cs.setString(6, "");//V_PARAM1
			cs.setString(7, "");//V_PARAM2
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DLVY_AMT", rs.getString("DLVY_AMT"));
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
			
			cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_QTY);//V_QTY
			cs.setString(4, "");//V_REGION
			cs.setString(5, V_KM);//V_KM
			cs.setString(6, "");//V_PARAM1
			cs.setString(7, "");//V_PARAM2
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CHG_AMT", rs.getString("CHG_AMT"));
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
			
			cs = conn.prepareCall("call USP_B_PORT_CHG_HDR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_CH_NO
			cs.setString(4, V_YYYY);//V_YYYY
			cs.setString(5, V_QUT_SEQ);//V_QUT_SEQ
			cs.setString(6, "");//V_FROM_NAT
			cs.setString(7, "");//V_LOAD_PORT
			cs.setString(8, "");//V_BS_STAT
			cs.setString(9, "");//V_US_STAT
			cs.setString(10, "");//V_GY_STAT
			cs.setString(11, "");//V_IC_STAT
			cs.setString(12, "");//V_BASE_AR_PORT
			cs.setString(13, "");//V_USE_20FT
			cs.setString(14, "");//V_USE_40FT
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("QUT_SEQ", rs.getString("QUT_SEQ"));
				subObject.put("CH_NO", rs.getString("CH_NO"));
				subObject.put("FROM_NAT", rs.getString("FROM_NAT"));
				subObject.put("LOAD_PORT", rs.getString("LOAD_PORT"));
				subObject.put("BS_STAT", rs.getString("BS_STAT"));
				subObject.put("US_STAT", rs.getString("US_STAT"));
				subObject.put("GY_STAT", rs.getString("GY_STAT"));
				subObject.put("IC_STAT", rs.getString("IC_STAT"));
				subObject.put("BASE_AR_PORT", rs.getString("BASE_AR_PORT"));
				subObject.put("USE_20FT", rs.getString("USE_20FT"));
				subObject.put("USE_40FT", rs.getString("USE_40FT"));
				subObject.put("SUM_USE_FT", rs.getString("SUM_USE_FT"));
				
				subObject.put("BS_20FT_OCF", rs.getString("BS_20FT_OCF"));
				subObject.put("BS_20FT_LSS", rs.getString("BS_20FT_LSS"));
				subObject.put("BS_20FT_THC", rs.getString("BS_20FT_THC"));
				subObject.put("BS_20FT_WFG", rs.getString("BS_20FT_WFG"));
				subObject.put("BS_20FT_DOC", rs.getString("BS_20FT_DOC"));
				subObject.put("BS_20FT_CCL", rs.getString("BS_20FT_CCL"));
				
				subObject.put("BS_40FT_OCF", rs.getString("BS_40FT_OCF"));
				subObject.put("BS_40FT_LSS", rs.getString("BS_40FT_LSS"));
				subObject.put("BS_40FT_THC", rs.getString("BS_40FT_THC"));
				subObject.put("BS_40FT_WFG", rs.getString("BS_40FT_WFG"));
				subObject.put("BS_40FT_DOC", rs.getString("BS_40FT_DOC"));
				subObject.put("BS_40FT_CCL", rs.getString("BS_40FT_CCL"));
				
				subObject.put("US_20FT_OCF", rs.getString("US_20FT_OCF"));
				subObject.put("US_20FT_LSS", rs.getString("US_20FT_LSS"));
				subObject.put("US_20FT_THC", rs.getString("US_20FT_THC"));
				subObject.put("US_20FT_WFG", rs.getString("US_20FT_WFG"));
				subObject.put("US_20FT_DOC", rs.getString("US_20FT_DOC"));
				subObject.put("US_20FT_CCL", rs.getString("US_20FT_CCL"));
				
				subObject.put("US_40FT_OCF", rs.getString("US_40FT_OCF"));
				subObject.put("US_40FT_LSS", rs.getString("US_40FT_LSS"));
				subObject.put("US_40FT_THC", rs.getString("US_40FT_THC"));
				subObject.put("US_40FT_WFG", rs.getString("US_40FT_WFG"));
				subObject.put("US_40FT_DOC", rs.getString("US_40FT_DOC"));
				subObject.put("US_40FT_CCL", rs.getString("US_40FT_CCL"));
				
				subObject.put("GY_20FT_OCF", rs.getString("GY_20FT_OCF"));
				subObject.put("GY_20FT_LSS", rs.getString("GY_20FT_LSS"));
				subObject.put("GY_20FT_THC", rs.getString("GY_20FT_THC"));
				subObject.put("GY_20FT_WFG", rs.getString("GY_20FT_WFG"));
				subObject.put("GY_20FT_DOC", rs.getString("GY_20FT_DOC"));
				subObject.put("GY_20FT_CCL", rs.getString("GY_20FT_CCL"));
				
				subObject.put("GY_40FT_OCF", rs.getString("GY_40FT_OCF"));
				subObject.put("GY_40FT_LSS", rs.getString("GY_40FT_LSS"));
				subObject.put("GY_40FT_THC", rs.getString("GY_40FT_THC"));
				subObject.put("GY_40FT_WFG", rs.getString("GY_40FT_WFG"));
				subObject.put("GY_40FT_DOC", rs.getString("GY_40FT_DOC"));
				subObject.put("GY_40FT_CCL", rs.getString("GY_40FT_CCL"));
				
				subObject.put("IC_20FT_OCF", rs.getString("IC_20FT_OCF"));
				subObject.put("IC_20FT_LSS", rs.getString("IC_20FT_LSS"));
				subObject.put("IC_20FT_THC", rs.getString("IC_20FT_THC"));
				subObject.put("IC_20FT_WFG", rs.getString("IC_20FT_WFG"));
				subObject.put("IC_20FT_DOC", rs.getString("IC_20FT_DOC"));
				subObject.put("IC_20FT_CCL", rs.getString("IC_20FT_CCL"));
				
				subObject.put("IC_40FT_OCF", rs.getString("IC_40FT_OCF"));
				subObject.put("IC_40FT_LSS", rs.getString("IC_40FT_LSS"));
				subObject.put("IC_40FT_THC", rs.getString("IC_40FT_THC"));
				subObject.put("IC_40FT_WFG", rs.getString("IC_40FT_WFG"));
				subObject.put("IC_40FT_DOC", rs.getString("IC_40FT_DOC"));
				subObject.put("IC_40FT_CCL", rs.getString("IC_40FT_CCL"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("U")) {
			
			cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_QTY
			cs.setString(4, V_SEQ);//V_REGION
			cs.setString(5, "");//V_KM
			cs.setString(6, V_VALID_DT_FR);//V_VALID_DT_FR
			cs.setString(7, V_VALID_DT_TO);//V_VALID_DT_TO
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SH")) {
			
			cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_QTY
			cs.setString(4, V_SEQ);//V_REGION
			cs.setString(5, "");//V_KM
			cs.setString(6, "");//V_VALID_DT_FR
			cs.setString(7, "");//V_VALID_DT_TO
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_TYPE", rs.getString("S_TYPE"));
				subObject.put("VALID_DT_FR", rs.getString("VALID_DT_FR"));
				subObject.put("VALID_DT_TO", rs.getString("VALID_DT_TO"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("PORT")) {
			sql = " SELECT DISTINCT LOAD_PORT DTL_CD, LOAD_PORT DTL_NM ";
			sql += " FROM B_PORT_CHG_HDR_HSPF WHERE COMP_ID='"+ V_COMP_ID +"' ";
			sql += " AND YYYY='"+ V_YYYY +"' ";
			sql += " AND QUT_SEQ='"+ V_QUT_SEQ +"' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();

				subObject.put("DTL_CD", rs.getString("DTL_CD"));
				subObject.put("DTL_NM", rs.getString("DTL_NM"));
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
			String V_LOAD_PORT = request.getParameter("V_LOAD_PORT") == null ? "" : request.getParameter("V_LOAD_PORT").toUpperCase();
			String V_AR_PORT = request.getParameter("V_AR_PORT") == null ? "" : request.getParameter("V_AR_PORT").toUpperCase();
			String V_CONT_TYPE = request.getParameter("V_CONT_TYPE") == null ? "" : request.getParameter("V_CONT_TYPE").toUpperCase();
			
			cs = conn.prepareCall("call USP_B_PORT_CHG_HDR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_CH_NO
			cs.setString(4, V_YYYY);//V_YYYY
			cs.setString(5, V_QUT_SEQ);//V_QUT_SEQ
			cs.setString(6, "");//V_FROM_NAT
			cs.setString(7, V_LOAD_PORT);//V_LOAD_PORT
			cs.setString(8, V_CONT_TYPE);//V_BS_STAT
			cs.setString(9, "");//V_US_STAT
			cs.setString(10, "");//V_GY_STAT
			cs.setString(11, "");//V_IC_STAT
			cs.setString(12, V_AR_PORT);//V_BASE_AR_PORT
			cs.setString(13, "");//V_USE_20FT
			cs.setString(14, "");//V_USE_40FT
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BOAT_AMT", rs.getString("BOAT_AMT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} /* else if (V_TYPE.equals("SYNC")) {
			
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
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					V_SYS_TYPE = hashMap.get("SYS_TYPE") == null ? "" : hashMap.get("SYS_TYPE").toString();
					V_PGM_ID = hashMap.get("PGM_ID") == null ? "" : hashMap.get("PGM_ID").toString();
					String V_PGM_SP = hashMap.get("PGM_SP") == null ? "" : hashMap.get("PGM_SP").toString();
					String V_JSP_NM = hashMap.get("JSP_NM") == null ? "" : hashMap.get("JSP_NM").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_SYS_TYPE);//V_SYS_TYPE			
					cs.setString(4, V_UPPER_PGM_NM);//V_UPPER_PGM_NM			
					cs.setString(5, V_PGM_ID);//V_PGM_ID			
					cs.setString(6, V_PGM_NM);//V_PGM_NM			
					cs.setString(7, V_PGM_PATH);//V_PGM_PATH			
					cs.setString(8, V_PGM_SP);//V_PGM_SP
					cs.setString(9, V_USR_ID);//V_USR_ID
					cs.setString(10, V_JSP_NM);//V_JSP_NM
					cs.setString(11, V_REMARK);//V_REMARK
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				V_SYS_TYPE = jsondata.get("SYS_TYPE") == null ? "" : jsondata.get("SYS_TYPE").toString();
				V_PGM_ID = jsondata.get("PGM_ID") == null ? "" : jsondata.get("PGM_ID").toString();
				String V_PGM_SP = jsondata.get("PGM_SP") == null ? "" : jsondata.get("PGM_SP").toString();
				String V_JSP_NM = jsondata.get("JSP_NM") == null ? "" : jsondata.get("JSP_NM").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				cs = conn.prepareCall("call USP_S_EX_STR_DLVY_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_SYS_TYPE);//V_SYS_TYPE			
				cs.setString(4, V_UPPER_PGM_NM);//V_UPPER_PGM_NM			
				cs.setString(5, V_PGM_ID);//V_PGM_ID			
				cs.setString(6, V_PGM_NM);//V_PGM_NM			
				cs.setString(7, V_PGM_PATH);//V_PGM_PATH			
				cs.setString(8, V_PGM_SP);//V_PGM_SP
				cs.setString(9, V_USR_ID);//V_USR_ID
				cs.setString(10, V_JSP_NM);//V_JSP_NM
				cs.setString(11, V_REMARK);//V_REMARK
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
		} */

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


