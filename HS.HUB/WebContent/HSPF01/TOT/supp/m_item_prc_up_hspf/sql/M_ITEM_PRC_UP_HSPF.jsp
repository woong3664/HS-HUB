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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null || request.getParameter("V_YYYYMM").equals("") ? "" : request.getParameter("V_YYYYMM").toString().replaceAll("-","").substring(0, 6);
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_M_ITEM_PRC_UP_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM			
			cs.setString(4, "");//V_UP_NO			
			cs.setString(5, "");//V_STD_DT			
			cs.setString(6, "");//V_UP_TYPE			
			cs.setString(7, "");//V_ITEM_CD			
			cs.setString(8, "");//V_ITEM_NM
			cs.setString(9, "");//V_ITEM_TYPE_NM
			cs.setString(10, "");//V_M_BP_NM
			cs.setString(11, "");//V_MAKER
			cs.setString(12, "");//V_USE_AVG
			cs.setString(13, "");//V_CUR
			cs.setString(14, "");//V_XCHG_RT
			cs.setString(15, "");//V_UP_PRC
			cs.setString(16, "");//V_UP_YYYYMM
			cs.setString(17, "");//V_REMARK
			cs.setString(18, "");//V_CGP_NM
			cs.setString(19, "");//V_PARAM1
			cs.setString(20, "");//V_PARAM2
			cs.setString(21, "");//V_PARAM3
			cs.setString(22, "");//V_PARAM4
			cs.setString(23, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(24);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("UP_NO", rs.getString("UP_NO"));
				subObject.put("STD_DT", rs.getString("STD_DT"));
				subObject.put("UP_TYPE", rs.getString("UP_TYPE"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ITEM_TYPE_NM", rs.getString("ITEM_TYPE_NM"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("USE_AVG", rs.getString("USE_AVG"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
				subObject.put("UP_PRC", rs.getString("UP_PRC"));
				subObject.put("UP_YYYYMM", rs.getString("UP_YYYYMM"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("PAY_MM", rs.getString("PAY_MM"));
				subObject.put("PAY_YYYY", rs.getString("PAY_YYYY"));
				subObject.put("FILE_CNT", rs.getString("FILE_CNT"));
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
		else if (V_TYPE.equals("CUR")) {
			String V_YYYY = request.getParameter("V_YYYY") == null ? "" : request.getParameter("V_YYYY").toUpperCase();
			
			String sql = ""; 
			sql += " SELECT CUR, XCHG_RT "; 
			sql += " FROM B_PLAN_XCHG_RT_HSPF ";
			sql += " WHERE YYYY = '" + V_YYYY + "' ";
			sql += " AND DEPT_CD = '7101' ";
			sql += " AND COMP_ID = 'HSN' ";
			sql += " ORDER BY CUR ";

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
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
		else if (V_TYPE.equals("ITEM")) {
			cs = conn.prepareCall("call USP_M_ITEM_PRC_UP_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM			
			cs.setString(4, "");//V_UP_NO			
			cs.setString(5, "");//V_STD_DT			
			cs.setString(6, "");//V_UP_TYPE			
			cs.setString(7, "");//V_ITEM_CD			
			cs.setString(8, "");//V_ITEM_NM
			cs.setString(9, "");//V_ITEM_TYPE_NM
			cs.setString(10, "");//V_M_BP_NM
			cs.setString(11, "");//V_MAKER
			cs.setString(12, "");//V_USE_AVG
			cs.setString(13, "");//V_CUR
			cs.setString(14, "");//V_XCHG_RT
			cs.setString(15, "");//V_UP_PRC
			cs.setString(16, "");//V_UP_YYYYMM
			cs.setString(17, "");//V_REMARK
			cs.setString(18, "");//V_CGP_NM
			cs.setString(19, "");//V_PARAM1
			cs.setString(20, "");//V_PARAM2
			cs.setString(21, "");//V_PARAM3
			cs.setString(22, "");//V_PARAM4
			cs.setString(23, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(24);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("ITEM_TYPE_NM", rs.getString("ITEM_TYPE_NM"));
				subObject.put("USE_AVG", rs.getString("USE_AVG"));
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
		else if (V_TYPE.equals("MBP")) {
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
		} 
		else if (V_TYPE.equals("SYNC")) {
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
					String V_UP_NO = hashMap.get("UP_NO") == null ? "" : hashMap.get("UP_NO").toString();
					String V_STD_DT = hashMap.get("STD_DT") == null ? "" : hashMap.get("STD_DT").toString().substring(0, 10);
					String V_UP_TYPE = hashMap.get("UP_TYPE") == null ? "" : hashMap.get("UP_TYPE").toString();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					String V_ITEM_TYPE_NM = hashMap.get("ITEM_TYPE_NM") == null ? "" : hashMap.get("ITEM_TYPE_NM").toString();
					String V_M_BP_NM = hashMap.get("M_BP_NM") == null ? "" : hashMap.get("M_BP_NM").toString();
					String V_MAKER = hashMap.get("MAKER") == null ? "" : hashMap.get("MAKER").toString();
					String V_USE_AVG = hashMap.get("USE_AVG") == null ? "" : hashMap.get("USE_AVG").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_XCHG_RT = hashMap.get("XCHG_RT") == null ? "" : hashMap.get("XCHG_RT").toString();
					String V_UP_PRC = hashMap.get("UP_PRC") == null ? "" : hashMap.get("UP_PRC").toString();
					String V_UP_YYYYMM = hashMap.get("UP_YYYYMM") == null ? "" : hashMap.get("UP_YYYYMM").toString().replaceAll("-","").substring(0, 6);
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					String V_CGP_NM = hashMap.get("CGP_NM") == null ? "" : hashMap.get("CGP_NM").toString();

					cs = conn.prepareCall("call USP_M_ITEM_PRC_UP_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_YYYYMM			
					cs.setString(4, V_UP_NO);//V_UP_NO			
					cs.setString(5, V_STD_DT);//V_STD_DT			
					cs.setString(6, V_UP_TYPE);//V_UP_TYPE			
					cs.setString(7, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(8, V_ITEM_NM);//V_ITEM_NM
					cs.setString(9, V_ITEM_TYPE_NM);//V_ITEM_TYPE_NM
					cs.setString(10, V_M_BP_NM);//V_M_BP_NM
					cs.setString(11, V_MAKER);//V_MAKER
					cs.setString(12, V_USE_AVG);//V_USE_AVG
					cs.setString(13, V_CUR);//V_CUR
					cs.setString(14, V_XCHG_RT);//V_XCHG_RT
					cs.setString(15, V_UP_PRC);//V_UP_PRC
					cs.setString(16, V_UP_YYYYMM);//V_UP_YYYYMM
					cs.setString(17, V_REMARK);//V_REMARK
					cs.setString(18, V_CGP_NM);//V_CGP_NM
					cs.setString(19, "");//V_PARAM1
					cs.setString(20, "");//V_PARAM2
					cs.setString(21, "");//V_PARAM3
					cs.setString(22, "");//V_PARAM4
					cs.setString(23, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_UP_NO = jsondata.get("UP_NO") == null ? "" : jsondata.get("UP_NO").toString();
				String V_STD_DT = jsondata.get("STD_DT") == null ? "" : jsondata.get("STD_DT").toString().substring(0, 10);
				String V_UP_TYPE = jsondata.get("UP_TYPE") == null ? "" : jsondata.get("UP_TYPE").toString();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				String V_ITEM_TYPE_NM = jsondata.get("ITEM_TYPE_NM") == null ? "" : jsondata.get("ITEM_TYPE_NM").toString();
				String V_M_BP_NM = jsondata.get("M_BP_NM") == null ? "" : jsondata.get("M_BP_NM").toString();
				String V_MAKER = jsondata.get("MAKER") == null ? "" : jsondata.get("MAKER").toString();
				String V_USE_AVG = jsondata.get("USE_AVG") == null ? "" : jsondata.get("USE_AVG").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_XCHG_RT = jsondata.get("XCHG_RT") == null ? "" : jsondata.get("XCHG_RT").toString();
				String V_UP_PRC = jsondata.get("UP_PRC") == null ? "" : jsondata.get("UP_PRC").toString();
				String V_UP_YYYYMM = jsondata.get("UP_YYYYMM") == null ? "" : jsondata.get("UP_YYYYMM").toString().replaceAll("-","").substring(0, 6);
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				String V_CGP_NM = jsondata.get("CGP_NM") == null ? "" : jsondata.get("CGP_NM").toString();

				cs = conn.prepareCall("call USP_M_ITEM_PRC_UP_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_YYYYMM			
				cs.setString(4, V_UP_NO);//V_UP_NO			
				cs.setString(5, V_STD_DT);//V_STD_DT			
				cs.setString(6, V_UP_TYPE);//V_UP_TYPE			
				cs.setString(7, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(8, V_ITEM_NM);//V_ITEM_NM
				cs.setString(9, V_ITEM_TYPE_NM);//V_ITEM_TYPE_NM
				cs.setString(10, V_M_BP_NM);//V_M_BP_NM
				cs.setString(11, V_MAKER);//V_MAKER
				cs.setString(12, V_USE_AVG);//V_USE_AVG
				cs.setString(13, V_CUR);//V_CUR
				cs.setString(14, V_XCHG_RT);//V_XCHG_RT
				cs.setString(15, V_UP_PRC);//V_UP_PRC
				cs.setString(16, V_UP_YYYYMM);//V_UP_YYYYMM
				cs.setString(17, V_REMARK);//V_REMARK
				cs.setString(18, V_CGP_NM);//V_CGP_NM
				cs.setString(19, "");//V_PARAM1
				cs.setString(20, "");//V_PARAM2
				cs.setString(21, "");//V_PARAM3
				cs.setString(22, "");//V_PARAM4
				cs.setString(23, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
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


