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
		String V_IV_TYPE = request.getParameter("V_IV_TYPE") == null ? "" : request.getParameter("V_IV_TYPE").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_S_TYPE = request.getParameter("V_S_TYPE") == null ? "" : request.getParameter("V_S_TYPE").toUpperCase();
		String V_VALID_DT = request.getParameter("V_VALID_DT") == null || request.getParameter("V_VALID_DT").equals("") ? "" : request.getParameter("V_VALID_DT").toString().substring(0, 10);
		String V_REPORT_DT = request.getParameter("V_REPORT_DT") == null || request.getParameter("V_REPORT_DT").equals("") ? "" : request.getParameter("V_REPORT_DT").toString().substring(0, 10);
		String V_SEL_MM_FR = request.getParameter("V_SEL_MM_FR") == null || request.getParameter("V_SEL_MM_FR").equals("") ? "" : request.getParameter("V_SEL_MM_FR").toString().substring(0, 10);
		String V_SEL_MM_TO = request.getParameter("V_SEL_MM_TO") == null || request.getParameter("V_SEL_MM_TO").equals("") ? "" : request.getParameter("V_SEL_MM_TO").toString().substring(0, 10);
		
		if (V_IV_TYPE.equals("T")) {
			V_IV_TYPE = "";
		}
		
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PRC_NO
			cs.setString(4, V_IV_TYPE);//V_IV_TYPE			
			cs.setString(5, "");//V_VALID_DT			
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM			
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(9, V_ITEM_NM);	//V_ITEM_NM
			cs.setString(10, "");//V_CUR
			cs.setString(11, "");//V_M_PRC
			cs.setString(12, "");//V_REPORT_DT
			cs.setString(13, V_SEL_MM_FR);//V_SEL_MM_FR
			cs.setString(14, V_SEL_MM_TO);//V_SEL_MM_TO
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(17, V_S_TYPE);//V_S_TYPE
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("PRC_NO", rs.getString("PRC_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("OLD_M_PRC", rs.getString("OLD_M_PRC"));
				subObject.put("NEW_M_PRC", rs.getString("NEW_M_PRC"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("VALID_DT", rs.getString("VALID_DT"));
				subObject.put("CHG_WIDTH", rs.getString("CHG_WIDTH"));
				subObject.put("CHG_RATE", rs.getString("CHG_RATE"));
				subObject.put("CHG_RATE", rs.getString("CHG_RATE"));
				subObject.put("REPORT_DT", rs.getString("REPORT_DT"));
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
			cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PRC_NO
			cs.setString(4, "");//V_IV_TYPE			
			cs.setString(5, "");//V_VALID_DT			
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM			
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(9, V_ITEM_NM);	//V_ITEM_NM
			cs.setString(10, "");//V_CUR
			cs.setString(11, "");//V_M_PRC
			cs.setString(12, "");//V_TEMP1
			cs.setString(13, V_SEL_MM_FR);//V_SEL_MM_FR
			cs.setString(14, V_SEL_MM_TO);//V_SEL_MM_TO
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(17, "");//V_TEMP2
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("IV_TYPE_NM", rs.getString("IV_TYPE_NM"));
				subObject.put("CUR", rs.getString("CUR"));

				subObject.put("BF_3_01", rs.getString("BF_3_01"));	
				subObject.put("BF_3_02", rs.getString("BF_3_02"));
				subObject.put("BF_3_03", rs.getString("BF_3_03"));
				subObject.put("BF_3_04", rs.getString("BF_3_04"));
				subObject.put("BF_3_05", rs.getString("BF_3_05"));
				subObject.put("BF_3_06", rs.getString("BF_3_06"));
				subObject.put("BF_3_07", rs.getString("BF_3_07"));
				subObject.put("BF_3_08", rs.getString("BF_3_08"));
				subObject.put("BF_3_09", rs.getString("BF_3_09"));
				subObject.put("BF_3_10", rs.getString("BF_3_10"));
				subObject.put("BF_3_11", rs.getString("BF_3_11"));
				subObject.put("BF_3_12", rs.getString("BF_3_12"));
				
				subObject.put("BF_2_01", rs.getString("BF_2_01"));
				subObject.put("BF_2_02", rs.getString("BF_2_02"));
				subObject.put("BF_2_03", rs.getString("BF_2_03"));
				subObject.put("BF_2_04", rs.getString("BF_2_04"));
				subObject.put("BF_2_05", rs.getString("BF_2_05"));
				subObject.put("BF_2_06", rs.getString("BF_2_06"));
				subObject.put("BF_2_07", rs.getString("BF_2_07"));
				subObject.put("BF_2_08", rs.getString("BF_2_08"));
				subObject.put("BF_2_09", rs.getString("BF_2_09"));
				subObject.put("BF_2_10", rs.getString("BF_2_10"));
				subObject.put("BF_2_11", rs.getString("BF_2_11"));
				subObject.put("BF_2_12", rs.getString("BF_2_12"));

				subObject.put("BF_1_01", rs.getString("BF_1_01"));
				subObject.put("BF_1_02", rs.getString("BF_1_02"));
				subObject.put("BF_1_03", rs.getString("BF_1_03"));
				subObject.put("BF_1_04", rs.getString("BF_1_04"));
				subObject.put("BF_1_05", rs.getString("BF_1_05"));
				subObject.put("BF_1_06", rs.getString("BF_1_06"));
				subObject.put("BF_1_07", rs.getString("BF_1_07"));
				subObject.put("BF_1_08", rs.getString("BF_1_08"));
				subObject.put("BF_1_09", rs.getString("BF_1_09"));
				subObject.put("BF_1_10", rs.getString("BF_1_10"));
				subObject.put("BF_1_11", rs.getString("BF_1_11"));
				subObject.put("BF_1_12", rs.getString("BF_1_12"));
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

		} else if (V_TYPE.equals("PRC")) {
			
			String V_CUR = request.getParameter("V_CUR") == null ? "" : request.getParameter("V_CUR").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PRC_NO
			cs.setString(4, V_IV_TYPE);//V_IV_TYPE			
			cs.setString(5, V_VALID_DT);//V_VALID_DT			
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(7, "");//V_M_BP_NM			
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(9, "");	//V_ITEM_NM
			cs.setString(10, V_CUR);//V_CUR
			cs.setString(11, "");//V_M_PRC
			cs.setString(12, "");//V_TEMP1
			cs.setString(13, "");//V_SEL_MM_FR
			cs.setString(14, "");//V_SEL_MM_TO
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(17, "");//V_TEMP2
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("OLD_M_PRC", rs.getString("OLD_M_PRC"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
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
					V_VALID_DT = hashMap.get("VALID_DT") == null || hashMap.get("VALID_DT").equals("null")? "" : hashMap.get("VALID_DT").toString().substring(0, 10);
					V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					V_M_BP_NM = hashMap.get("M_BP_NM") == null ? "" : hashMap.get("M_BP_NM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					V_IV_TYPE = hashMap.get("IV_TYPE") == null ? "" : hashMap.get("IV_TYPE").toString();
					String V_PRC_NO = hashMap.get("PRC_NO") == null ? "" : hashMap.get("PRC_NO").toString();
					V_REPORT_DT = hashMap.get("REPORT_DT") == null || hashMap.get("REPORT_DT").equals("null")? "" : hashMap.get("REPORT_DT").toString();
					if(V_REPORT_DT.length() < 10) {
						V_REPORT_DT = V_REPORT_DT + "-01";
					} else {
						V_REPORT_DT = V_REPORT_DT.substring(0, 10);
					}
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_M_PRC = hashMap.get("NEW_M_PRC") == null ? "" : hashMap.get("NEW_M_PRC").toString();

					cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_PRC_NO);//V_PRC_NO
					cs.setString(4, V_IV_TYPE);//V_IV_TYPE			
					cs.setString(5, V_VALID_DT);//V_VALID_DT			
					cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
					cs.setString(7, V_M_BP_NM);//V_M_BP_NM			
					cs.setString(8, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(9, V_ITEM_NM);	//V_ITEM_NM
					cs.setString(10, V_CUR);//V_CUR
					cs.setString(11, V_M_PRC);//V_M_PRC
					cs.setString(12, V_REPORT_DT);//V_REPORT_DT
					cs.setString(13, "");//V_SEL_MM_FR
					cs.setString(14, "");//V_SEL_MM_TO
					cs.setString(15, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(17, "");//V_TEMP2
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_VALID_DT = jsondata.get("VALID_DT") == null || jsondata.get("VALID_DT").equals("null")? "" : jsondata.get("VALID_DT").toString().substring(0, 10);
				V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				V_M_BP_NM = jsondata.get("M_BP_NM") == null ? "" : jsondata.get("M_BP_NM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				V_IV_TYPE = jsondata.get("IV_TYPE") == null ? "" : jsondata.get("IV_TYPE").toString();
				String V_PRC_NO = jsondata.get("PRC_NO") == null ? "" : jsondata.get("PRC_NO").toString();
				V_REPORT_DT = jsondata.get("REPORT_DT") == null || jsondata.get("REPORT_DT").equals("null")? "" : jsondata.get("REPORT_DT").toString();
				if(V_REPORT_DT.length() < 10) {
					V_REPORT_DT = V_REPORT_DT + "-01";
				} else {
					V_REPORT_DT = V_REPORT_DT.substring(0, 10);
				}
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_M_PRC = jsondata.get("NEW_M_PRC") == null ? "" : jsondata.get("NEW_M_PRC").toString();

				cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_PRC_NO);//V_PRC_NO
				cs.setString(4, V_IV_TYPE);//V_IV_TYPE			
				cs.setString(5, V_VALID_DT);//V_VALID_DT			
				cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
				cs.setString(7, V_M_BP_NM);//V_M_BP_NM			
				cs.setString(8, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(9, V_ITEM_NM);	//V_ITEM_NM
				cs.setString(10, V_CUR);//V_CUR
				cs.setString(11, V_M_PRC);//V_M_PRC
				cs.setString(12, V_REPORT_DT);//V_REPORT_DT
				cs.setString(13, "");//V_SEL_MM_FR
				cs.setString(14, "");//V_SEL_MM_TO
				cs.setString(15, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(17, "");//V_TEMP2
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


