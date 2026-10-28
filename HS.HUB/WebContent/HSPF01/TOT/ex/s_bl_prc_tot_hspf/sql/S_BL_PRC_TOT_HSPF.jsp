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
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_SEL_FR = request.getParameter("V_SEL_FR") == null || request.getParameter("V_SEL_FR").equals("") ? "" : request.getParameter("V_SEL_FR").toString().replaceAll("-","").substring(0, 6);
		String V_SEL_TO = request.getParameter("V_SEL_TO") == null || request.getParameter("V_SEL_TO").equals("") ? "" : request.getParameter("V_SEL_TO").toString().replaceAll("-","").substring(0, 6);
		
		String V_SEL_FR4 = request.getParameter("V_SEL_FR4") == null || request.getParameter("V_SEL_FR4").equals("") ? "" : request.getParameter("V_SEL_FR4").toString().substring(0, 10);
		String V_SEL_TO4 = request.getParameter("V_SEL_TO4") == null || request.getParameter("V_SEL_TO4").equals("") ? "" : request.getParameter("V_SEL_TO4").toString().substring(0, 10);
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		
		if (V_TYPE.equals("S") || V_TYPE.equals("S2")) {
			cs = conn.prepareCall("call USP_003_S_BL_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, V_BP_CD);//V_BP_CD			
			cs.setString(5, V_BP_NM);//V_BP_NM			
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(8, V_SEL_FR);//V_SEL_FR			
			cs.setString(9, V_SEL_TO);	//V_SEL_TO
			cs.setString(10, "");//V_CUR
			cs.setString(11, "");//V_PRICE
			cs.setString(12, "");//V_BP_ITEM_CD
			cs.setString(13, "");//V_PARAM1
			cs.setString(14, "");//V_PARAM2
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				if (V_TYPE.equals("S")) {
					subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
					subObject.put("BP_ITEM_NM", rs.getString("BP_ITEM_NM"));
				} else {
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				}
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("OLD_PRICE", rs.getString("OLD_PRICE"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("CHG_WIDTH", rs.getString("CHG_WIDTH"));
				subObject.put("CHG_RATE", rs.getString("CHG_RATE"));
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

		} else if (V_TYPE.equals("S1") || V_TYPE.equals("S3")) {
			cs = conn.prepareCall("call USP_003_S_BL_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, V_BP_CD);//V_BP_CD			
			cs.setString(5, V_BP_NM);//V_BP_NM			
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(8, V_SEL_FR);//V_SEL_FR			
			cs.setString(9, V_SEL_TO);	//V_SEL_TO
			cs.setString(10, "");//V_CUR
			cs.setString(11, "");//V_PRICE
			cs.setString(12, "");//V_BP_ITEM_CD
			cs.setString(13, "");//V_PARAM1
			cs.setString(14, "");//V_PARAM2
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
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

		} else if (V_TYPE.equals("S4")) {
			cs = conn.prepareCall("call USP_003_S_BL_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, V_S_BP_CD);//V_BP_CD			
			cs.setString(5, V_S_BP_NM);//V_BP_NM			
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(8, V_SEL_FR4);//V_SEL_FR			
			cs.setString(9, V_SEL_TO4);	//V_SEL_TO
			cs.setString(10, "");//V_CUR
			cs.setString(11, "");//V_PRICE
			cs.setString(12, "");//V_BP_ITEM_CD
			cs.setString(13, V_M_BP_CD);//V_PARAM1
			cs.setString(14, V_M_BP_NM);//V_PARAM2
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("M_PRC", rs.getString("M_PRC"));
				subObject.put("S_PRC", rs.getString("S_PRC"));
				subObject.put("S_AMT", rs.getString("S_AMT"));
				subObject.put("M_AMT", rs.getString("M_AMT"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("DN_PF", rs.getString("DN_PF"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SBP")) {
			String sql = "SELECT A.BP_CD BP_CD, A.BP_NM BP_NM, B.PAY_DUR, B.IN_TERMS, B.PAY_METH                    ";
			sql += "  FROM B_BIZ_HSPF A                                                                                 ";
			sql += "  INNER JOIN (SELECT COMP_ID, BP_CD FROM B_BIZ_TRADE_INFO GROUP BY COMP_ID, BP_CD) C                ";
			sql += "  ON A.COMP_ID = C.COMP_ID                                                                          ";
			sql += "  AND A.BP_CD = C.BP_CD                                                                             ";
			sql += "  LEFT OUTER JOIN (                                                                                 ";
			sql += "    SELECT BP_CD,MAX(PAY_DUR) PAY_DUR,MAX(PAY_METH) PAY_METH,MAX(IN_TERMS) IN_TERMS                 ";
			sql += "         , MAX(DISCHGE_PORT) DISCHGE_PORT, MAX(LOADING_PORT) LOADING_PORT FROM B_BP_PAY_DUR_TOT_HSPF";
			sql += "        WHERE TYPE_CD = 'O' AND (BP_CD, SEQ) IN                                                     ";
			sql += "        (SELECT BP_CD,MAX(SEQ) FROM B_BP_PAY_DUR_TOT_HSPF WHERE TYPE_CD = 'O' GROUP BY BP_CD)       ";
			sql += "        GROUP BY BP_CD) B                                                                           ";
			sql += "    ON A.BP_CD = B.BP_CD                                                                            ";
			sql += "    WHERE A.COMP_ID = '" + V_COMP_ID + "'                                                           ";
			sql += "    ORDER BY A.BP_CD;                                                                               ";

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("PAY_DUR", rs.getString("PAY_DUR"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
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
			String sql = "SELECT A.BP_CD BP_CD, A.BP_NM BP_NM, B.PAY_DUR, B.IN_TERMS, B.PAY_METH                    ";
			sql += "  FROM B_BIZ_HSPF A                                                                                 ";
			sql += "  INNER JOIN (SELECT B.COMP_ID, B.BP_CD FROM B_BIZ_TRADE_INFO A INNER JOIN M_PO_HDR_TOT_HSPF B ON A.COMP_ID = B.COMP_ID AND A.BP_CD = B.S_BP_CD GROUP BY B.COMP_ID, B.BP_CD) C ";
			sql += "  ON A.COMP_ID = C.COMP_ID                                                                          ";
			sql += "  AND A.BP_CD = C.BP_CD                                                                             ";
			sql += "  LEFT OUTER JOIN (                                                                                 ";
			sql += "    SELECT BP_CD,MAX(PAY_DUR) PAY_DUR,MAX(PAY_METH) PAY_METH,MAX(IN_TERMS) IN_TERMS                 ";
			sql += "         , MAX(DISCHGE_PORT) DISCHGE_PORT, MAX(LOADING_PORT) LOADING_PORT FROM B_BP_PAY_DUR_TOT_HSPF";
			sql += "        WHERE TYPE_CD = 'I' AND (BP_CD, SEQ) IN                                                     ";
			sql += "        (SELECT BP_CD,MAX(SEQ) FROM B_BP_PAY_DUR_TOT_HSPF WHERE TYPE_CD = 'I' GROUP BY BP_CD)       ";
			sql += "        GROUP BY BP_CD) B                                                                           ";
			sql += "    ON A.BP_CD = B.BP_CD                                                                            ";
			sql += "    WHERE A.COMP_ID = '" + V_COMP_ID + "'                                                           ";
			sql += "    ORDER BY A.BP_CD;                                                                               ";

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("PAY_DUR", rs.getString("PAY_DUR"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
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
			sql += " SELECT B.ITEM_CD, B.ITEM_NM, A.BP_ITEM_CD, A.BP_ITEM_NM "; 
			sql += " FROM B_ITEM_SALE_HSPF A ";
			sql += " LEFT OUTER JOIN B_ITEM_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.ITEM_CD = B.ITEM_CD ";
			sql += " WHERE A.BP_CD LIKE '%" + V_BP_CD + "%' ";
			sql += " AND A.COMP_ID = '" + V_COMP_ID + "' ";
			sql += " AND A.VALID_DT = (SELECT MAX(VALID_DT) FROM B_ITEM_SALE_HSPF WHERE ITEM_CD = A.ITEM_CD AND BP_CD = A.BP_CD AND COMP_ID = '" + V_COMP_ID + "') ";
			sql += " ORDER BY A.ITEM_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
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

		} else if (V_TYPE.equals("PRC") || V_TYPE.equals("PRC2")) {
			
			String V_CUR = request.getParameter("V_CUR") == null ? "" : request.getParameter("V_CUR").toUpperCase();
			String V_YYYYMM = request.getParameter("V_YYYYMM") == null || request.getParameter("V_YYYYMM").equals("") ? "" : request.getParameter("V_YYYYMM").toString().replaceAll("-","").substring(0, 6);
			
			cs = conn.prepareCall("call USP_003_S_BL_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_BP_CD);//V_BP_CD			
			cs.setString(5, "");//V_BP_NM			
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(7, "");//V_ITEM_NM			
			cs.setString(8, "");//V_SEL_FR			
			cs.setString(9, "");//V_SEL_TO
			cs.setString(10, V_CUR);//V_CUR
			cs.setString(11, "");//V_PRICE
			cs.setString(12, "");//V_BP_ITEM_CD
			cs.setString(13, "");//V_PARAM1
			cs.setString(14, "");//V_PARAM2
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("OLD_PRICE", rs.getString("OLD_PRICE"));
				subObject.put("CUR", rs.getString("CUR"));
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
					String V_YYYYMM = hashMap.get("YYYYMM") == null || hashMap.get("YYYYMM").equals("null")? "" : hashMap.get("YYYYMM").toString().replaceAll("-","").substring(0, 6);
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_XCHG_RT = hashMap.get("XCHG_RT") == null ? "" : hashMap.get("XCHG_RT").toString();
					String V_PRICE = hashMap.get("PRICE") == null ? "" : hashMap.get("PRICE").toString();

					cs = conn.prepareCall("call USP_003_S_BL_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_BP_CD);//V_BP_CD			
					cs.setString(5, "");//V_BP_NM			
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(7, "");//V_ITEM_NM			
					cs.setString(8, "");//V_SEL_FR			
					cs.setString(9, "");//V_SEL_TO
					cs.setString(10, V_CUR);//V_CUR
					cs.setString(11, V_PRICE);//V_PRICE
					cs.setString(12, "");//V_BP_ITEM_CD
					cs.setString(13, "");//V_PARAM1
					cs.setString(14, "");//V_PARAM2
					cs.setString(15, V_XCHG_RT);//V_XCHG_RT
					cs.setString(16, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_YYYYMM = jsondata.get("YYYYMM") == null || jsondata.get("YYYYMM").equals("null")? "" : jsondata.get("YYYYMM").toString().replaceAll("-","").substring(0, 6);
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_XCHG_RT = jsondata.get("XCHG_RT") == null ? "" : jsondata.get("XCHG_RT").toString();
				String V_PRICE = jsondata.get("PRICE") == null ? "" : jsondata.get("PRICE").toString();

				cs = conn.prepareCall("call USP_003_S_BL_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_BP_CD);//V_BP_CD			
				cs.setString(5, "");//V_BP_NM			
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(7, "");//V_ITEM_NM			
				cs.setString(8, "");//V_SEL_FR			
				cs.setString(9, "");//V_SEL_TO
				cs.setString(10, V_CUR);//V_CUR
				cs.setString(11, V_PRICE);//V_PRICE
				cs.setString(12, "");//V_BP_ITEM_CD
				cs.setString(13, "");//V_PARAM1
				cs.setString(14, "");//V_PARAM2
				cs.setString(15, V_XCHG_RT);//V_XCHG_RT
				cs.setString(16, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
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


