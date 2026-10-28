<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@page import="org.apache.commons.lang.StringUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "^" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "^" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_S_TYPE = request.getParameter("V_S_TYPE") == null ? "^" : request.getParameter("V_S_TYPE").toUpperCase();
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").toUpperCase();
		String V_GROUP_TYPE_CD = request.getParameter("V_GROUP_TYPE_CD") == null ? "" : request.getParameter("V_GROUP_TYPE_CD").toUpperCase();
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		//조회
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_M_REG_INSPECT_PLAN(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_S_TYPE);//V_S_TYPE
			cs.setString(4, V_YYYYMM);//V_YYYYMM
			cs.setString(5, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM
			cs.setString(8, V_BP_CD);//V_BP_CD
			cs.setString(9, "");//V_FROM_DT
			cs.setString(10, "");//V_TO_DT
			cs.setString(11, "");//V_PLAN_NO
			cs.setString(12, "");//V_GROUP_TYPE_DTL_CD
			cs.setString(13, "");//V_SL_NM
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(15);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PLAN_NO", rs.getString("PLAN_NO"));
				subObject.put("GROUP_TYPE_CD", rs.getString("GROUP_TYPE_CD"));
				subObject.put("GROUP_TYPE_NM", rs.getString("GROUP_TYPE_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("GROUP_TYPE_DTL_CD", rs.getString("GROUP_TYPE_DTL_CD"));
				subObject.put("GROUP_TYPE_DTL_NM", rs.getString("GROUP_TYPE_DTL_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("FROM_DT", rs.getString("FROM_DT"));
				subObject.put("TO_DT", rs.getString("TO_DT"));
				subObject.put("PER_DAY", rs.getString("PER_DAY"));
				subObject.put("PROG_RATE", rs.getString("PROG_RATE"));
				subObject.put("SL_NM", rs.getString("SL_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

			//아이템수정
		} else if (V_TYPE.equals("MBP")) {
			String sql = ""; 
			sql += " SELECT BP_NM M_BP_NM, BP_CD M_BP_CD "; 
			sql += " FROM B_BIZ_HSPF ";
			sql += " WHERE BIZ_TYPE IN ('S','T') "; 
			sql += " AND COMP_ID = 'HSN' "; 
			sql += " ORDER BY BP_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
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
					V_GROUP_TYPE_CD = hashMap.get("GROUP_TYPE_CD") == null ? "" : hashMap.get("GROUP_TYPE_CD").toString();
					V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					V_M_BP_NM = hashMap.get("M_BP_NM") == null ? "" : hashMap.get("M_BP_NM").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_PLAN_NO = hashMap.get("PLAN_NO") == null ? "" : hashMap.get("PLAN_NO").toString();
					String V_GROUP_TYPE_DTL_CD = hashMap.get("GROUP_TYPE_DTL_CD") == null ? "" : hashMap.get("GROUP_TYPE_DTL_CD").toString();
					String V_FROM_DT = hashMap.get("FROM_DT") == null ? "" : hashMap.get("FROM_DT").toString().substring(0, 10);
					String V_TO_DT = hashMap.get("TO_DT") == null ? "" : hashMap.get("TO_DT").toString().substring(0, 10);
					String V_SL_NM = hashMap.get("SL_NM") == null ? "" : hashMap.get("SL_NM").toString();

					cs = conn.prepareCall("call USP_M_REG_INSPECT_PLAN(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, "");//V_S_TYPE
					cs.setString(4, "");//V_YYYYMM
					cs.setString(5, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
					cs.setString(6, V_M_BP_CD);//V_M_BP_CD
					cs.setString(7, V_M_BP_NM);//V_M_BP_NM
					cs.setString(8, V_BP_CD);//V_BP_CD
					cs.setString(9, V_FROM_DT);//V_FROM_DT
					cs.setString(10, V_TO_DT);//V_TO_DT
					cs.setString(11, V_PLAN_NO);//V_PLAN_NO
					cs.setString(12, V_GROUP_TYPE_DTL_CD);//V_GROUP_TYPE_DTL_CD
					cs.setString(13, V_SL_NM);//V_SL_NM
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_GROUP_TYPE_CD = jsondata.get("GROUP_TYPE_CD") == null ? "" : jsondata.get("GROUP_TYPE_CD").toString();
				V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				V_M_BP_NM = jsondata.get("M_BP_NM") == null ? "" : jsondata.get("M_BP_NM").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_PLAN_NO = jsondata.get("PLAN_NO") == null ? "" : jsondata.get("PLAN_NO").toString();
				String V_GROUP_TYPE_DTL_CD = jsondata.get("GROUP_TYPE_DTL_CD") == null ? "" : jsondata.get("GROUP_TYPE_DTL_CD").toString();
				String V_FROM_DT = jsondata.get("FROM_DT") == null ? "" : jsondata.get("FROM_DT").toString().substring(0, 10);
				String V_TO_DT = jsondata.get("TO_DT") == null ? "" : jsondata.get("TO_DT").toString().substring(0, 10);
				String V_SL_NM = jsondata.get("SL_NM") == null ? "" : jsondata.get("SL_NM").toString();

				cs = conn.prepareCall("call USP_M_REG_INSPECT_PLAN(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, "");//V_S_TYPE
				cs.setString(4, "");//V_YYYYMM
				cs.setString(5, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
				cs.setString(6, V_M_BP_CD);//V_M_BP_CD
				cs.setString(7, V_M_BP_NM);//V_M_BP_NM
				cs.setString(8, V_BP_CD);//V_BP_CD
				cs.setString(9, V_FROM_DT);//V_FROM_DT
				cs.setString(10, V_TO_DT);//V_TO_DT
				cs.setString(11, V_PLAN_NO);//V_PLAN_NO
				cs.setString(12, V_GROUP_TYPE_DTL_CD);//V_GROUP_TYPE_DTL_CD
				cs.setString(13, V_SL_NM);//V_SL_NM
				cs.setString(14, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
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
	}
%>



