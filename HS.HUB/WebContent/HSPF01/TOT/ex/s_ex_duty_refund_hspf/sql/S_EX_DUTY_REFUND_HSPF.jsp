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
		String V_BP_ALIAS = request.getParameter("V_BP_ALIAS") == null ? "" : request.getParameter("V_BP_ALIAS").toUpperCase();
		String V_ACC_NO = request.getParameter("V_ACC_NO") == null ? "" : request.getParameter("V_ACC_NO").toUpperCase();
		String V_ED_NO = request.getParameter("V_ED_NO") == null ? "" : request.getParameter("V_ED_NO").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_SEL_FR = request.getParameter("V_SEL_FR") == null || request.getParameter("V_SEL_FR").equals("") ? "" : request.getParameter("V_SEL_FR").toString().replaceAll("-","").substring(0, 6);
		String V_SEL_TO = request.getParameter("V_SEL_TO") == null || request.getParameter("V_SEL_TO").equals("") ? "" : request.getParameter("V_SEL_TO").toString().replaceAll("-","").substring(0, 6);
		String V_IM_DT_FR = request.getParameter("V_IM_DT_FR") == null || request.getParameter("V_IM_DT_FR").equals("") ? "" : request.getParameter("V_IM_DT_FR").toString().replaceAll("-","").substring(0, 8);
		String V_IM_DT_TO = request.getParameter("V_IM_DT_TO") == null || request.getParameter("V_IM_DT_TO").equals("") ? "" : request.getParameter("V_IM_DT_TO").toString().replaceAll("-","").substring(0, 8);
		
		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_S_EX_DUTY_REFUND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_SEL_FR);//V_SEL_FR
			cs.setString(4, V_SEL_TO);//V_SEL_TO			
			cs.setString(5, V_BP_ALIAS);//V_BP_ALIAS			
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM			
			cs.setString(8, "");//V_IM_DT_FR			
			cs.setString(9, "");//V_IM_DT_TO
			cs.setString(10, "");//V_ACC_NO
			cs.setString(11, V_ED_NO);//V_ED_NO
			cs.setString(12, "");//V_YYYY
			cs.setString(13, "");//V_SUB_NO
			cs.setString(14, "");//V_ACC_SEQ
			cs.setString(15, "");//V_ITEM_CD2
			cs.setString(16, "");//V_ITEM_TYPE
			cs.setString(17, "");//V_ED_COL
			cs.setString(18, "");//V_ED_ROW
			cs.setString(19, "");//V_IM_DT
			cs.setString(20, "");//V_CAPA
			cs.setString(21, "");//V_UNIT
			cs.setString(22, "");//V_PRICE
			cs.setString(23, "");//V_HS_CD
			cs.setString(24, "");//V_DUTY_TAX
			cs.setString(25, "");//V_IN_TAX
			cs.setString(26, "");//V_EDU_TAX
			cs.setString(27, "");//V_SPC_TAX
			cs.setString(28, "");//V_TOT_TAX
			cs.setString(29, "");//V_REMARK
			cs.setString(30, "");//V_DE_RATE
			cs.setString(31, "");//V_REMAIN_QTY
			cs.setString(32, "");//V_REMAIN_TAX
			cs.setString(33, "");//V_PARAM1
			cs.setString(34, "");//V_PARAM2
			cs.setString(35, "");//V_PARAM3
			cs.setString(36, "");//V_PARAM4
			cs.setString(37, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(38, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(38);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BP_ALIAS", rs.getString("BP_ALIAS"));
				subObject.put("IV_QTY", rs.getString("IV_QTY"));
				subObject.put("IV_CUR", rs.getString("IV_CUR"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IV_DOC_PRC", rs.getString("IV_DOC_PRC"));
				subObject.put("IV_PRC", rs.getString("IV_PRC"));
				subObject.put("IV_DOC_AMT", rs.getString("IV_DOC_AMT"));
				subObject.put("IV_LOC_AMT", rs.getString("IV_LOC_AMT"));
				subObject.put("BILL_CUR", rs.getString("BILL_CUR"));
				subObject.put("BILL_QTY", rs.getString("BILL_QTY"));
				subObject.put("BILL_PRC", rs.getString("BILL_PRC"));
				subObject.put("BILL_LOC_PRC", rs.getString("BILL_LOC_PRC"));
				subObject.put("BILL_DOC_AMT", rs.getString("BILL_DOC_AMT"));
				subObject.put("BILL_LOC_AMT", rs.getString("BILL_LOC_AMT"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("ED_NO", rs.getString("ED_NO"));
				subObject.put("END_YN", rs.getString("END_YN"));
				subObject.put("REF_DUTY_TAX", rs.getString("REF_DUTY_TAX"));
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
			cs = conn.prepareCall("call USP_003_S_EX_DUTY_REFUND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_SEL_FR
			cs.setString(4, "");//V_SEL_TO			
			cs.setString(5, "");//V_BP_ALIAS			
			cs.setString(6, "");//V_ITEM_CD			
			cs.setString(7, "");//V_ITEM_NM			
			cs.setString(8, V_IM_DT_FR);//V_IM_DT_FR			
			cs.setString(9, V_IM_DT_TO);//V_IM_DT_TO
			cs.setString(10, V_ACC_NO);//V_ACC_NO
			cs.setString(11, V_ED_NO);//V_ED_NO
			cs.setString(12, "");//V_YYYY
			cs.setString(13, "");//V_SUB_NO
			cs.setString(14, "");//V_ACC_SEQ
			cs.setString(15, "");//V_ITEM_CD2
			cs.setString(16, "");//V_ITEM_TYPE
			cs.setString(17, "");//V_ED_COL
			cs.setString(18, "");//V_ED_ROW
			cs.setString(19, "");//V_IM_DT
			cs.setString(20, "");//V_CAPA
			cs.setString(21, "");//V_UNIT
			cs.setString(22, "");//V_PRICE
			cs.setString(23, "");//V_HS_CD
			cs.setString(24, "");//V_DUTY_TAX
			cs.setString(25, "");//V_IN_TAX
			cs.setString(26, "");//V_EDU_TAX
			cs.setString(27, "");//V_SPC_TAX
			cs.setString(28, "");//V_TOT_TAX
			cs.setString(29, "");//V_REMARK
			cs.setString(30, "");//V_DE_RATE
			cs.setString(31, "");//V_REMAIN_QTY
			cs.setString(32, "");//V_REMAIN_TAX
			cs.setString(33, "");//V_PARAM1
			cs.setString(34, "");//V_PARAM2
			cs.setString(35, "");//V_PARAM3
			cs.setString(36, "");//V_PARAM4
			cs.setString(37, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(38, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(38);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYY", rs.getString("YYYY"));
				subObject.put("SUB_NO", rs.getString("SUB_NO"));
				subObject.put("ACC_NO", rs.getString("ACC_NO"));
				subObject.put("ACC_SEQ", rs.getString("ACC_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_CD2", rs.getString("ITEM_CD2"));
				subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
				subObject.put("ED_NO", rs.getString("ED_NO"));
				subObject.put("ED_COL", rs.getString("ED_COL"));
				subObject.put("ED_ROW", rs.getString("ED_ROW"));
				subObject.put("IM_DT", rs.getString("IM_DT"));
				subObject.put("CAPA", rs.getString("CAPA"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("HS_CD", rs.getString("HS_CD"));
				subObject.put("DUTY_TAX", rs.getString("DUTY_TAX"));
				subObject.put("IN_TAX", rs.getString("IN_TAX"));
				subObject.put("EDU_TAX", rs.getString("EDU_TAX"));
				subObject.put("SPC_TAX", rs.getString("SPC_TAX"));
				subObject.put("TOT_TAX", rs.getString("TOT_TAX"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("DE_RATE", rs.getString("DE_RATE"));
				subObject.put("REMAIN_QTY", rs.getString("REMAIN_QTY"));
				subObject.put("REMAIN_TAX", rs.getString("REMAIN_TAX"));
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
			String sql = "SELECT A.BP_CD S_BP_CD, A.BP_NM S_BP_NM, B.PAY_DUR, B.IN_TERMS, B.PAY_METH                    ";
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
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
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
			sql += " WHERE A.BP_CD LIKE '%" + "" + "%' ";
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
					String V_YYYY = hashMap.get("YYYY") == null || hashMap.get("YYYY").equals("null")? "" : hashMap.get("YYYY").toString();
					String V_SUB_NO = hashMap.get("SUB_NO") == null || hashMap.get("SUB_NO").equals("null")? "" : hashMap.get("SUB_NO").toString();
					V_ACC_NO = hashMap.get("ACC_NO") == null || hashMap.get("ACC_NO").equals("null")? "" : hashMap.get("ACC_NO").toString();
					String V_ACC_SEQ = hashMap.get("ACC_SEQ") == null || hashMap.get("ACC_SEQ").equals("null")? "" : hashMap.get("ACC_SEQ").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null || hashMap.get("ITEM_CD").equals("null")? "" : hashMap.get("ITEM_CD").toString();
					String V_ITEM_CD2 = hashMap.get("ITEM_CD2") == null || hashMap.get("ITEM_CD2").equals("null")? "" : hashMap.get("ITEM_CD2").toString();
					String V_ITEM_TYPE = hashMap.get("ITEM_TYPE") == null || hashMap.get("ITEM_TYPE").equals("null")? "" : hashMap.get("ITEM_TYPE").toString();
					V_ED_NO = hashMap.get("ED_NO") == null || hashMap.get("ED_NO").equals("null")? "" : hashMap.get("ED_NO").toString();
					String V_ED_COL = hashMap.get("ED_COL") == null || hashMap.get("ED_COL").equals("null")? "" : hashMap.get("ED_COL").toString();
					String V_ED_ROW = hashMap.get("ED_ROW") == null || hashMap.get("ED_ROW").equals("null")? "" : hashMap.get("ED_ROW").toString();
					String V_IM_DT = hashMap.get("IM_DT") == null || hashMap.get("IM_DT").equals("null")? "" : hashMap.get("IM_DT").toString();
					String V_CAPA = hashMap.get("CAPA") == null || hashMap.get("CAPA").equals("null")? "" : hashMap.get("CAPA").toString();
					String V_UNIT = hashMap.get("UNIT") == null || hashMap.get("UNIT").equals("null")? "" : hashMap.get("UNIT").toString();
					String V_PRICE = hashMap.get("PRICE") == null || hashMap.get("PRICE").equals("null")? "" : hashMap.get("PRICE").toString();
					String V_HS_CD = hashMap.get("HS_CD") == null || hashMap.get("HS_CD").equals("null")? "" : hashMap.get("HS_CD").toString();
					String V_DUTY_TAX = hashMap.get("DUTY_TAX") == null || hashMap.get("DUTY_TAX").equals("null")? "" : hashMap.get("DUTY_TAX").toString();
					String V_IN_TAX = hashMap.get("IN_TAX") == null || hashMap.get("IN_TAX").equals("null")? "" : hashMap.get("IN_TAX").toString();
					String V_EDU_TAX = hashMap.get("EDU_TAX") == null || hashMap.get("EDU_TAX").equals("null")? "" : hashMap.get("EDU_TAX").toString();
					String V_SPC_TAX = hashMap.get("SPC_TAX") == null || hashMap.get("SPC_TAX").equals("null")? "" : hashMap.get("SPC_TAX").toString();
					String V_TOT_TAX = hashMap.get("TOT_TAX") == null || hashMap.get("TOT_TAX").equals("null")? "" : hashMap.get("TOT_TAX").toString();
					String V_REMARK = hashMap.get("REMARK") == null || hashMap.get("REMARK").equals("null")? "" : hashMap.get("REMARK").toString();
					String V_DE_RATE = hashMap.get("DE_RATE") == null || hashMap.get("DE_RATE").equals("null")? "" : hashMap.get("DE_RATE").toString();
					String V_REMAIN_QTY = hashMap.get("REMAIN_QTY") == null || hashMap.get("REMAIN_QTY").equals("null")? "" : hashMap.get("REMAIN_QTY").toString();
					String V_REMAIN_TAX = hashMap.get("REMAIN_TAX") == null || hashMap.get("REMAIN_TAX").equals("null")? "" : hashMap.get("REMAIN_TAX").toString();

					cs = conn.prepareCall("call USP_003_S_EX_DUTY_REFUND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_SEL_FR
					cs.setString(4, "");//V_SEL_TO			
					cs.setString(5, "");//V_BP_ALIAS			
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(7, "");//V_ITEM_NM			
					cs.setString(8, "");//V_IM_DT_FR			
					cs.setString(9, "");//V_IM_DT_TO
					cs.setString(10, V_ACC_NO);//V_ACC_NO
					cs.setString(11, V_ED_NO);//V_ED_NO
					cs.setString(12, V_YYYY);//V_YYYY
					cs.setString(13, V_SUB_NO);//V_SUB_NO
					cs.setString(14, V_ACC_SEQ);//V_ACC_SEQ
					cs.setString(15, V_ITEM_CD2);//V_ITEM_CD2
					cs.setString(16, V_ITEM_TYPE);//V_ITEM_TYPE
					cs.setString(17, V_ED_COL);//V_ED_COL
					cs.setString(18, V_ED_ROW);//V_ED_ROW
					cs.setString(19, V_IM_DT);//V_IM_DT
					cs.setString(20, V_CAPA);//V_CAPA
					cs.setString(21, V_UNIT);//V_UNIT
					cs.setString(22, V_PRICE);//V_PRICE
					cs.setString(23, V_HS_CD);//V_HS_CD
					cs.setString(24, V_DUTY_TAX);//V_DUTY_TAX
					cs.setString(25, V_IN_TAX);//V_IN_TAX
					cs.setString(26, V_EDU_TAX);//V_EDU_TAX
					cs.setString(27, V_SPC_TAX);//V_SPC_TAX
					cs.setString(28, V_TOT_TAX);//V_TOT_TAX
					cs.setString(29, V_REMARK);//V_REMARK
					cs.setString(30, V_DE_RATE);//V_DE_RATE
					cs.setString(31, V_REMAIN_QTY);//V_REMAIN_QTY
					cs.setString(32, V_REMAIN_TAX);//V_REMAIN_TAX
					cs.setString(33, "");//V_PARAM1
					cs.setString(34, "");//V_PARAM2
					cs.setString(35, "");//V_PARAM3
					cs.setString(36, "");//V_PARAM4
					cs.setString(37, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(38, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_YYYY = jsondata.get("YYYY") == null || jsondata.get("YYYY").equals("null")? "" : jsondata.get("YYYY").toString();
				String V_SUB_NO = jsondata.get("SUB_NO") == null || jsondata.get("SUB_NO").equals("null")? "" : jsondata.get("SUB_NO").toString();
				V_ACC_NO = jsondata.get("ACC_NO") == null || jsondata.get("ACC_NO").equals("null")? "" : jsondata.get("ACC_NO").toString();
				String V_ACC_SEQ = jsondata.get("ACC_SEQ") == null || jsondata.get("ACC_SEQ").equals("null")? "" : jsondata.get("ACC_SEQ").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null || jsondata.get("ITEM_CD").equals("null")? "" : jsondata.get("ITEM_CD").toString();
				String V_ITEM_CD2 = jsondata.get("ITEM_CD2") == null || jsondata.get("ITEM_CD2").equals("null")? "" : jsondata.get("ITEM_CD2").toString();
				String V_ITEM_TYPE = jsondata.get("ITEM_TYPE") == null || jsondata.get("ITEM_TYPE").equals("null")? "" : jsondata.get("ITEM_TYPE").toString();
				V_ED_NO = jsondata.get("ED_NO") == null || jsondata.get("ED_NO").equals("null")? "" : jsondata.get("ED_NO").toString();
				String V_ED_COL = jsondata.get("ED_COL") == null || jsondata.get("ED_COL").equals("null")? "" : jsondata.get("ED_COL").toString();
				String V_ED_ROW = jsondata.get("ED_ROW") == null || jsondata.get("ED_ROW").equals("null")? "" : jsondata.get("ED_ROW").toString();
				String V_IM_DT = jsondata.get("IM_DT") == null || jsondata.get("IM_DT").equals("null")? "" : jsondata.get("IM_DT").toString();
				String V_CAPA = jsondata.get("CAPA") == null || jsondata.get("CAPA").equals("null")? "" : jsondata.get("CAPA").toString();
				String V_UNIT = jsondata.get("UNIT") == null || jsondata.get("UNIT").equals("null")? "" : jsondata.get("UNIT").toString();
				String V_PRICE = jsondata.get("PRICE") == null || jsondata.get("PRICE").equals("null")? "" : jsondata.get("PRICE").toString();
				String V_HS_CD = jsondata.get("HS_CD") == null || jsondata.get("HS_CD").equals("null")? "" : jsondata.get("HS_CD").toString();
				String V_DUTY_TAX = jsondata.get("DUTY_TAX") == null || jsondata.get("DUTY_TAX").equals("null")? "" : jsondata.get("DUTY_TAX").toString();
				String V_IN_TAX = jsondata.get("IN_TAX") == null || jsondata.get("IN_TAX").equals("null")? "" : jsondata.get("IN_TAX").toString();
				String V_EDU_TAX = jsondata.get("EDU_TAX") == null || jsondata.get("EDU_TAX").equals("null")? "" : jsondata.get("EDU_TAX").toString();
				String V_SPC_TAX = jsondata.get("SPC_TAX") == null || jsondata.get("SPC_TAX").equals("null")? "" : jsondata.get("SPC_TAX").toString();
				String V_TOT_TAX = jsondata.get("TOT_TAX") == null || jsondata.get("TOT_TAX").equals("null")? "" : jsondata.get("TOT_TAX").toString();
				String V_REMARK = jsondata.get("REMARK") == null || jsondata.get("REMARK").equals("null")? "" : jsondata.get("REMARK").toString();
				String V_DE_RATE = jsondata.get("DE_RATE") == null || jsondata.get("DE_RATE").equals("null")? "" : jsondata.get("DE_RATE").toString();
				String V_REMAIN_QTY = jsondata.get("REMAIN_QTY") == null || jsondata.get("REMAIN_QTY").equals("null")? "" : jsondata.get("REMAIN_QTY").toString();
				String V_REMAIN_TAX = jsondata.get("REMAIN_TAX") == null || jsondata.get("REMAIN_TAX").equals("null")? "" : jsondata.get("REMAIN_TAX").toString();

				cs = conn.prepareCall("call USP_003_S_EX_DUTY_REFUND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_SEL_FR
				cs.setString(4, "");//V_SEL_TO			
				cs.setString(5, "");//V_BP_ALIAS			
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(7, "");//V_ITEM_NM			
				cs.setString(8, "");//V_IM_DT_FR			
				cs.setString(9, "");//V_IM_DT_TO
				cs.setString(10, V_ACC_NO);//V_ACC_NO
				cs.setString(11, V_ED_NO);//V_ED_NO
				cs.setString(12, V_YYYY);//V_YYYY
				cs.setString(13, V_SUB_NO);//V_SUB_NO
				cs.setString(14, V_ACC_SEQ);//V_ACC_SEQ
				cs.setString(15, V_ITEM_CD2);//V_ITEM_CD2
				cs.setString(16, V_ITEM_TYPE);//V_ITEM_TYPE
				cs.setString(17, V_ED_COL);//V_ED_COL
				cs.setString(18, V_ED_ROW);//V_ED_ROW
				cs.setString(19, V_IM_DT);//V_IM_DT
				cs.setString(20, V_CAPA);//V_CAPA
				cs.setString(21, V_UNIT);//V_UNIT
				cs.setString(22, V_PRICE);//V_PRICE
				cs.setString(23, V_HS_CD);//V_HS_CD
				cs.setString(24, V_DUTY_TAX);//V_DUTY_TAX
				cs.setString(25, V_IN_TAX);//V_IN_TAX
				cs.setString(26, V_EDU_TAX);//V_EDU_TAX
				cs.setString(27, V_SPC_TAX);//V_SPC_TAX
				cs.setString(28, V_TOT_TAX);//V_TOT_TAX
				cs.setString(29, V_REMARK);//V_REMARK
				cs.setString(30, V_DE_RATE);//V_DE_RATE
				cs.setString(31, V_REMAIN_QTY);//V_REMAIN_QTY
				cs.setString(32, V_REMAIN_TAX);//V_REMAIN_TAX
				cs.setString(33, "");//V_PARAM1
				cs.setString(34, "");//V_PARAM2
				cs.setString(35, "");//V_PARAM3
				cs.setString(36, "");//V_PARAM4
				cs.setString(37, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(38, com.tmax.tibero.TbTypes.CURSOR);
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


