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
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_PLAN_TYPE = request.getParameter("V_PLAN_TYPE") == null ? "" : request.getParameter("V_PLAN_TYPE").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_DEPT_CD = request.getParameter("V_DEPT_CD") == null ? "" : request.getParameter("V_DEPT_CD").toUpperCase();
		String V_SEL_YY = request.getParameter("V_SEL_YY") == null || request.getParameter("V_SEL_YY").equals("") ? "" : request.getParameter("V_SEL_YY").toString().substring(0, 4);
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_I_BP_PLAN_UPLOAD_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PN_NO
			cs.setString(4, "");//V_PN_SEQ
			cs.setString(5, V_SEL_YY);//V_YYYY
			cs.setString(6, V_S_BP_CD);//V_S_BP_CD
			cs.setString(7, V_DEPT_CD);//V_DEPT_CD
			cs.setString(8, V_PLAN_TYPE);//V_PLAN_TYPE			
			cs.setString(9, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(10, V_M_BP_NM);//V_M_BP_NM			
			cs.setString(11, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(12, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(13, "");	//V_CUR
			cs.setString(14, "");//V_IV_TYPE
			cs.setString(15, "");//V_ITEM_GROUP_TYPE
			cs.setString(16, "");//V_ITEM_GROUP_TYPE2
			cs.setString(17, "");//V_PLAN_M1
			cs.setString(18, "");//V_PLAN_M2
			cs.setString(19, "");//V_PLAN_M3
			cs.setString(20, "");//V_PLAN_M4
			cs.setString(21, "");//V_PLAN_M5
			cs.setString(22, "");//V_PLAN_M6
			cs.setString(23, "");//V_PLAN_M7
			cs.setString(24, "");//V_PLAN_M8
			cs.setString(25, "");//V_PLAN_M9
			cs.setString(26, "");//V_PLAN_M10
			cs.setString(27, "");//V_PLAN_M11
			cs.setString(28, "");//V_PLAN_M12
			cs.setString(29, "");//V_PARAM1
			cs.setString(30, "");//V_PARAM2
			cs.setString(31, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(32, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(32);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PN_NO", rs.getString("PN_NO"));
				subObject.put("PN_SEQ", rs.getString("PN_SEQ"));
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("PLAN_TYPE", rs.getString("PLAN_TYPE"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ITEM_GROUP_TYPE", rs.getString("ITEM_GROUP_TYPE"));
				subObject.put("ITEM_GROUP_TYPE2", rs.getString("ITEM_GROUP_TYPE2"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("PLAN_M1", rs.getString("PLAN_M1"));
				subObject.put("PLAN_M2", rs.getString("PLAN_M2"));
				subObject.put("PLAN_M3", rs.getString("PLAN_M3"));
				subObject.put("PLAN_M4", rs.getString("PLAN_M4"));
				subObject.put("PLAN_M5", rs.getString("PLAN_M5"));
				subObject.put("PLAN_M6", rs.getString("PLAN_M6"));
				subObject.put("PLAN_M7", rs.getString("PLAN_M7"));
				subObject.put("PLAN_M8", rs.getString("PLAN_M8"));
				subObject.put("PLAN_M9", rs.getString("PLAN_M9"));
				subObject.put("PLAN_M10", rs.getString("PLAN_M10"));
				subObject.put("PLAN_M11", rs.getString("PLAN_M11"));
				subObject.put("PLAN_M12", rs.getString("PLAN_M12"));
				subObject.put("QTY_M1", rs.getString("QTY_M1"));
				subObject.put("QTY_M2", rs.getString("QTY_M2"));
				subObject.put("QTY_M3", rs.getString("QTY_M3"));
				subObject.put("QTY_M4", rs.getString("QTY_M4"));
				subObject.put("QTY_M5", rs.getString("QTY_M5"));
				subObject.put("QTY_M6", rs.getString("QTY_M6"));
				subObject.put("QTY_M7", rs.getString("QTY_M7"));
				subObject.put("QTY_M8", rs.getString("QTY_M8"));
				subObject.put("QTY_M9", rs.getString("QTY_M9"));
				subObject.put("QTY_M10", rs.getString("QTY_M10"));
				subObject.put("QTY_M11", rs.getString("QTY_M11"));
				subObject.put("QTY_M12", rs.getString("QTY_M12"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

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

		} else if (V_TYPE.equals("ITEM")) {
			String sql = ""; 
			sql += " SELECT B.ITEM_CD, B.ITEM_NM "; 
			sql += " FROM B_ITEM_SUPP_HSPF A ";
			sql += " LEFT OUTER JOIN B_ITEM_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.ITEM_CD = B.ITEM_CD ";
			sql += " WHERE BP_CD LIKE '%" + V_M_BP_CD + "%' "; 
			sql += " ORDER BY A.ITEM_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if(V_TYPE.equals("DEPT")){
			String sql = "";
			sql += " SELECT TRIM(DEPT_CD) DEPT_CD, TRIM(DEPT_NM) DEPT_NM FROM B_ACCT_DEPT@HSN_LINK ";
			sql += " WHERE DEPT_CD >= '1000' AND ORG_CHANGE_ID = (SELECT MAX(ORG_CHANGE_ID) FROM B_ACCT_DEPT@HSN_LINK) ORDER BY DEPT_CD ";
			
			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DEPT_CD", rs.getString("DEPT_CD"));
				subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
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
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					V_M_BP_NM = hashMap.get("M_BP_NM") == null ? "" : hashMap.get("M_BP_NM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					V_PLAN_TYPE = hashMap.get("PLAN_TYPE") == null ? "" : hashMap.get("PLAN_TYPE").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_PN_NO = hashMap.get("PN_NO") == null ? "" : hashMap.get("PN_NO").toString();
					String V_PN_SEQ = hashMap.get("PN_SEQ") == null ? "" : hashMap.get("PN_SEQ").toString();
					String V_IV_TYPE = hashMap.get("IV_TYPE") == null ? "" : hashMap.get("IV_TYPE").toString();
					String V_YYYY = hashMap.get("YYYY") == null ? "" : hashMap.get("YYYY").toString();
					String V_ITEM_GROUP_TYPE = hashMap.get("ITEM_GROUP_TYPE") == null ? "" : hashMap.get("ITEM_GROUP_TYPE").toString();
					String V_ITEM_GROUP_TYPE2 = hashMap.get("ITEM_GROUP_TYPE2") == null ? "" : hashMap.get("ITEM_GROUP_TYPE2").toString();
					String V_PLAN_M1 = hashMap.get("PLAN_M1") == null ? "" : hashMap.get("PLAN_M1").toString();
					String V_PLAN_M2 = hashMap.get("PLAN_M2") == null ? "" : hashMap.get("PLAN_M2").toString();
					String V_PLAN_M3 = hashMap.get("PLAN_M3") == null ? "" : hashMap.get("PLAN_M3").toString();
					String V_PLAN_M4 = hashMap.get("PLAN_M4") == null ? "" : hashMap.get("PLAN_M4").toString();
					String V_PLAN_M5 = hashMap.get("PLAN_M5") == null ? "" : hashMap.get("PLAN_M5").toString();
					String V_PLAN_M6 = hashMap.get("PLAN_M6") == null ? "" : hashMap.get("PLAN_M6").toString();
					String V_PLAN_M7 = hashMap.get("PLAN_M7") == null ? "" : hashMap.get("PLAN_M7").toString();
					String V_PLAN_M8 = hashMap.get("PLAN_M8") == null ? "" : hashMap.get("PLAN_M8").toString();
					String V_PLAN_M9 = hashMap.get("PLAN_M9") == null ? "" : hashMap.get("PLAN_M9").toString();
					String V_PLAN_M10 = hashMap.get("PLAN_M10") == null ? "" : hashMap.get("PLAN_M10").toString();
					String V_PLAN_M11 = hashMap.get("PLAN_M11") == null ? "" : hashMap.get("PLAN_M11").toString();
					String V_PLAN_M12 = hashMap.get("PLAN_M12") == null ? "" : hashMap.get("PLAN_M12").toString();

					cs = conn.prepareCall("call USP_003_I_BP_PLAN_UPLOAD_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_PN_NO);//V_PN_NO
					cs.setString(4, V_PN_SEQ);//V_PN_SEQ
					cs.setString(5, V_YYYY);//V_YYYY
					cs.setString(6, V_S_BP_CD);//V_S_BP_CD
					cs.setString(7, V_DEPT_CD);//V_DEPT_CD
					cs.setString(8, V_PLAN_TYPE);//V_PLAN_TYPE			
					cs.setString(9, V_M_BP_CD);//V_M_BP_CD			
					cs.setString(10, V_M_BP_NM);//V_M_BP_NM			
					cs.setString(11, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(12, V_ITEM_NM);//V_ITEM_NM			
					cs.setString(13, V_CUR);	//V_CUR
					cs.setString(14, V_IV_TYPE);//V_IV_TYPE
					cs.setString(15, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
					cs.setString(16, V_ITEM_GROUP_TYPE2);//V_ITEM_GROUP_TYPE2
					cs.setString(17, V_PLAN_M1);//V_PLAN_M1
					cs.setString(18, V_PLAN_M2);//V_PLAN_M2
					cs.setString(19, V_PLAN_M3);//V_PLAN_M3
					cs.setString(20, V_PLAN_M4);//V_PLAN_M4
					cs.setString(21, V_PLAN_M5);//V_PLAN_M5
					cs.setString(22, V_PLAN_M6);//V_PLAN_M6
					cs.setString(23, V_PLAN_M7);//V_PLAN_M7
					cs.setString(24, V_PLAN_M8);//V_PLAN_M8
					cs.setString(25, V_PLAN_M9);//V_PLAN_M9
					cs.setString(26, V_PLAN_M10);//V_PLAN_M10
					cs.setString(27, V_PLAN_M11);//V_PLAN_M11
					cs.setString(28, V_PLAN_M12);//V_PLAN_M12
					cs.setString(29, "");//V_PARAM1
					cs.setString(30, "");//V_PARAM2
					cs.setString(31, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(32, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				V_M_BP_NM = jsondata.get("M_BP_NM") == null ? "" : jsondata.get("M_BP_NM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				V_PLAN_TYPE = jsondata.get("PLAN_TYPE") == null ? "" : jsondata.get("PLAN_TYPE").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_PN_NO = jsondata.get("PN_NO") == null ? "" : jsondata.get("PN_NO").toString();
				String V_PN_SEQ = jsondata.get("PN_SEQ") == null ? "" : jsondata.get("PN_SEQ").toString();
				String V_IV_TYPE = jsondata.get("IV_TYPE") == null ? "" : jsondata.get("IV_TYPE").toString();
				String V_YYYY = jsondata.get("YYYY") == null ? "" : jsondata.get("YYYY").toString();
				String V_ITEM_GROUP_TYPE = jsondata.get("ITEM_GROUP_TYPE") == null ? "" : jsondata.get("ITEM_GROUP_TYPE").toString();
				String V_ITEM_GROUP_TYPE2 = jsondata.get("ITEM_GROUP_TYPE2") == null ? "" : jsondata.get("ITEM_GROUP_TYPE2").toString();
				String V_PLAN_M1 = jsondata.get("PLAN_M1") == null ? "" : jsondata.get("PLAN_M1").toString();
				String V_PLAN_M2 = jsondata.get("PLAN_M2") == null ? "" : jsondata.get("PLAN_M2").toString();
				String V_PLAN_M3 = jsondata.get("PLAN_M3") == null ? "" : jsondata.get("PLAN_M3").toString();
				String V_PLAN_M4 = jsondata.get("PLAN_M4") == null ? "" : jsondata.get("PLAN_M4").toString();
				String V_PLAN_M5 = jsondata.get("PLAN_M5") == null ? "" : jsondata.get("PLAN_M5").toString();
				String V_PLAN_M6 = jsondata.get("PLAN_M6") == null ? "" : jsondata.get("PLAN_M6").toString();
				String V_PLAN_M7 = jsondata.get("PLAN_M7") == null ? "" : jsondata.get("PLAN_M7").toString();
				String V_PLAN_M8 = jsondata.get("PLAN_M8") == null ? "" : jsondata.get("PLAN_M8").toString();
				String V_PLAN_M9 = jsondata.get("PLAN_M9") == null ? "" : jsondata.get("PLAN_M9").toString();
				String V_PLAN_M10 = jsondata.get("PLAN_M10") == null ? "" : jsondata.get("PLAN_M10").toString();
				String V_PLAN_M11 = jsondata.get("PLAN_M11") == null ? "" : jsondata.get("PLAN_M11").toString();
				String V_PLAN_M12 = jsondata.get("PLAN_M12") == null ? "" : jsondata.get("PLAN_M12").toString();

				cs = conn.prepareCall("call USP_003_I_BP_PLAN_UPLOAD_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_PN_NO);//V_PN_NO
				cs.setString(4, V_PN_SEQ);//V_PN_SEQ
				cs.setString(5, V_YYYY);//V_YYYY
				cs.setString(6, V_S_BP_CD);//V_S_BP_CD
				cs.setString(7, V_DEPT_CD);//V_DEPT_CD
				cs.setString(8, V_PLAN_TYPE);//V_PLAN_TYPE			
				cs.setString(9, V_M_BP_CD);//V_M_BP_CD			
				cs.setString(10, V_M_BP_NM);//V_M_BP_NM			
				cs.setString(11, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(12, V_ITEM_NM);//V_ITEM_NM			
				cs.setString(13, V_CUR);	//V_CUR
				cs.setString(14, V_IV_TYPE);//V_IV_TYPE
				cs.setString(15, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
				cs.setString(16, V_ITEM_GROUP_TYPE2);//V_ITEM_GROUP_TYPE2
				cs.setString(17, V_PLAN_M1);//V_PLAN_M1
				cs.setString(18, V_PLAN_M2);//V_PLAN_M2
				cs.setString(19, V_PLAN_M3);//V_PLAN_M3
				cs.setString(20, V_PLAN_M4);//V_PLAN_M4
				cs.setString(21, V_PLAN_M5);//V_PLAN_M5
				cs.setString(22, V_PLAN_M6);//V_PLAN_M6
				cs.setString(23, V_PLAN_M7);//V_PLAN_M7
				cs.setString(24, V_PLAN_M8);//V_PLAN_M8
				cs.setString(25, V_PLAN_M9);//V_PLAN_M9
				cs.setString(26, V_PLAN_M10);//V_PLAN_M10
				cs.setString(27, V_PLAN_M11);//V_PLAN_M11
				cs.setString(28, V_PLAN_M12);//V_PLAN_M12
				cs.setString(29, "");//V_PARAM1
				cs.setString(30, "");//V_PARAM2
				cs.setString(31, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(32, com.tmax.tibero.TbTypes.CURSOR);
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


