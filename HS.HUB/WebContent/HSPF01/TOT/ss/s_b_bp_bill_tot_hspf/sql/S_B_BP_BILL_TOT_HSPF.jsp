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
<%@ page import="java.util.*"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD");
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD");
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		String V_S_DN_MNTH = request.getParameter("V_S_DN_MNTH") == null || request.getParameter("V_S_DN_MNTH").equals("") ? "" : request.getParameter("V_S_DN_MNTH").toString().substring(0, 10);
		String V_IM_TYPE = request.getParameter("V_IM_TYPE") == null ? "" : request.getParameter("V_IM_TYPE").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_IV_TYPE = request.getParameter("V_IV_TYPE") == null ? "" : request.getParameter("V_IV_TYPE").toUpperCase();
		
		String V_SEL_MM_FR = request.getParameter("V_SEL_MM_FR") == null || request.getParameter("V_SEL_MM_FR").equals("") ? "" : request.getParameter("V_SEL_MM_FR").toString().substring(0, 10);
		String V_SEL_MM_TO = request.getParameter("V_SEL_MM_TO") == null || request.getParameter("V_SEL_MM_TO").equals("") ? "" : request.getParameter("V_SEL_MM_TO").toString().substring(0, 10);
		String V_TO_SALES_GRP = request.getParameter("V_TO_SALES_GRP") == null ? "" : request.getParameter("V_TO_SALES_GRP").toUpperCase();
		
		if (V_TYPE.equals("LS")) {
			cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE			
			cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
			cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM
			cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
			cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
			cs.setString(10, V_ITEM_NM);//V_ITEM_NM
			cs.setString(11, V_IV_TYPE);//V_IV_TYPE
			cs.setString(12, "");//V_M_PRC
			cs.setString(13, "");//V_M_LOC_PRC
			cs.setString(14, "");//V_M_AMT
			cs.setString(15, "");//V_M_LOC_AMT
			cs.setString(16, "");//V_CUR
			cs.setString(17, "");//V_S_PRC
			cs.setString(18, "");//V_S_LOC_PRC
			cs.setString(19, "");//V_S_AMT
			cs.setString(20, "");//V_S_LOC_AMT
			cs.setString(21, "");//V_DN_NO
			cs.setString(22, "");//V_DN_SEQ
			cs.setString(23, "");//V_MARGIN_AMT
			cs.setString(24, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(26, "");//V_BL_DOC_NO
			cs.setString(27, "");//V_MVMT_SOJE_QTY
			cs.setString(28, "");//V_MVMT_NO
			cs.setString(29, "");//V_PARAM1
			cs.setString(30, "");//V_PARAM2
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(25);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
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
		
		else if (V_TYPE.equals("RS")) {
			cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE			
			cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
			cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM
			cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
			cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
			cs.setString(10, V_ITEM_NM);//V_ITEM_NM
			cs.setString(11, V_IV_TYPE);//V_IV_TYPE
			cs.setString(12, "");//V_M_PRC
			cs.setString(13, "");//V_M_LOC_PRC
			cs.setString(14, "");//V_M_AMT
			cs.setString(15, "");//V_M_LOC_AMT
			cs.setString(16, "");//V_CUR
			cs.setString(17, "");//V_S_PRC
			cs.setString(18, "");//V_S_LOC_PRC
			cs.setString(19, "");//V_S_AMT
			cs.setString(20, "");//V_S_LOC_AMT
			cs.setString(21, "");//V_DN_NO
			cs.setString(22, "");//V_DN_SEQ
			cs.setString(23, "");//V_MARGIN_AMT
			cs.setString(24, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(26, "");//V_BL_DOC_NO
			cs.setString(27, "");//V_MVMT_SOJE_QTY
			cs.setString(28, "");//V_MVMT_NO
			cs.setString(29, "");//V_PARAM1
			cs.setString(30, "");//V_PARAM2
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(25);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
				subObject.put("M_LOC_PRC", rs.getString("M_LOC_PRC"));
				subObject.put("M_PRC", rs.getString("M_PRC"));
				subObject.put("M_AMT", rs.getString("M_AMT"));
				subObject.put("M_LOC_AMT", rs.getString("M_LOC_AMT"));
				subObject.put("MARGIN_AMT", rs.getString("MARGIN_AMT"));
				subObject.put("S_CUR", rs.getString("S_CUR"));
				subObject.put("S_XCHG_RT", rs.getString("S_XCHG_RT"));
				subObject.put("S_LOC_PRC", rs.getString("S_LOC_PRC"));
				subObject.put("S_PRC", rs.getString("S_PRC"));
				subObject.put("S_AMT", rs.getString("S_AMT"));
				subObject.put("S_LOC_AMT", rs.getString("S_LOC_AMT"));
				subObject.put("DN_NO", rs.getString("DN_NO"));
				subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				subObject.put("S_DN_MNTH", rs.getString("S_DN_MNTH"));
				subObject.put("INSRT_YN", rs.getString("INSRT_YN"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("GR_DT", rs.getString("GR_DT"));
				subObject.put("MVMT_NO", rs.getString("MVMT_NO"));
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
		
		else if (V_TYPE.equals("RS2")) {
			cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE			
			cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
			cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM
			cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
			cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
			cs.setString(10, V_ITEM_NM);//V_ITEM_NM
			cs.setString(11, V_IV_TYPE);//V_IV_TYPE
			cs.setString(12, "");//V_M_PRC
			cs.setString(13, "");//V_M_LOC_PRC
			cs.setString(14, "");//V_M_AMT
			cs.setString(15, "");//V_M_LOC_AMT
			cs.setString(16, "");//V_CUR
			cs.setString(17, "");//V_S_PRC
			cs.setString(18, "");//V_S_LOC_PRC
			cs.setString(19, "");//V_S_AMT
			cs.setString(20, "");//V_S_LOC_AMT
			cs.setString(21, "");//V_DN_NO
			cs.setString(22, "");//V_DN_SEQ
			cs.setString(23, "");//V_MARGIN_AMT
			cs.setString(24, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(26, "");//V_BL_DOC_NO
			cs.setString(27, "");//V_MVMT_SOJE_QTY
			cs.setString(28, "");//V_MVMT_NO
			cs.setString(29, "");//V_PARAM1
			cs.setString(30, "");//V_PARAM2
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(25);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("CUR", rs.getString("CUR"));
				//subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
				subObject.put("M_PRC", rs.getString("M_PRC"));
				subObject.put("MARGIN_AMT", rs.getString("MARGIN_AMT"));
				subObject.put("S_PRC", rs.getString("S_PRC"));
				subObject.put("S_DN_MNTH", rs.getString("S_DN_MNTH"));
				subObject.put("INSRT_YN", rs.getString("INSRT_YN"));
				subObject.put("MVMT_BL_QTY", rs.getString("MVMT_BL_QTY"));
				subObject.put("MVMT_SOJE_QTY", rs.getString("MVMT_SOJE_QTY"));
				subObject.put("MVMT_UNIT", rs.getString("MVMT_UNIT"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("MVMT_NO", rs.getString("MVMT_NO"));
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
		
		else if (V_TYPE.equals("S3")) {
			cs = conn.prepareCall("call USP_003_S_BILL_STAT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_SEL_MM_FR);//V_SEL_MM_FR			
			cs.setString(4, V_SEL_MM_TO);//V_SEL_MM_TO			
			cs.setString(5, V_TO_SALES_GRP);//V_TO_SALES_GRP			
			cs.setString(6, V_M_BP_CD);	//V_M_BP_CD
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD
			cs.setString(9, V_ITEM_NM);//V_ITEM_NM
			cs.setString(10, "");//V_PARAM1
			cs.setString(11, "");//V_PARAM2
			cs.setString(12, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("TO_SALES_GRP", rs.getString("TO_SALES_GRP"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("IM_TYPE_NM", rs.getString("IM_TYPE_NM"));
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

		}

		else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");

			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			String V_IN_NO2 = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					V_S_DN_MNTH = hashMap.get("S_DN_MNTH") == null || hashMap.get("S_DN_MNTH").equals("null")? "" : hashMap.get("S_DN_MNTH").toString().substring(0, 10);
					String V_M_PRC = hashMap.get("M_PRC") == null ? "" : hashMap.get("M_PRC").toString();
					String V_M_LOC_PRC = hashMap.get("M_LOC_PRC") == null ? "" : hashMap.get("M_LOC_PRC").toString();
					String V_M_AMT = hashMap.get("M_AMT") == null ? "" : hashMap.get("M_AMT").toString();
					String V_M_LOC_AMT = hashMap.get("M_LOC_AMT") == null ? "" : hashMap.get("M_LOC_AMT").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_S_PRC = hashMap.get("S_PRC") == null ? "" : hashMap.get("S_PRC").toString();
					String V_S_LOC_PRC = hashMap.get("S_LOC_PRC") == null ? "" : hashMap.get("S_LOC_PRC").toString();
					String V_S_AMT = hashMap.get("S_AMT") == null ? "" : hashMap.get("S_AMT").toString();
					String V_S_LOC_AMT = hashMap.get("S_LOC_AMT") == null ? "" : hashMap.get("S_LOC_AMT").toString();
					String V_DN_NO = hashMap.get("DN_NO") == null ? "" : hashMap.get("DN_NO").toString();
					String V_DN_SEQ = hashMap.get("DN_SEQ") == null ? "" : hashMap.get("DN_SEQ").toString();
					String V_MARGIN_AMT = hashMap.get("MARGIN_AMT") == null ? "" : hashMap.get("MARGIN_AMT").toString();
					String V_MVMT_NO = hashMap.get("MVMT_NO") == null ? "" : hashMap.get("MVMT_NO").toString();
					
					cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE			
					cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
					cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
					cs.setString(5, V_S_BP_NM);//V_S_BP_NM
					cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
					cs.setString(7, V_M_BP_NM);//V_M_BP_NM
					cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
					cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
					cs.setString(10, V_ITEM_NM);//V_ITEM_NM
					cs.setString(11, V_IV_TYPE);//V_IV_TYPE
					cs.setString(12, V_M_PRC);//V_M_PRC
					cs.setString(13, V_M_LOC_PRC);//V_M_LOC_PRC
					cs.setString(14, V_M_AMT);//V_M_AMT
					cs.setString(15, V_M_LOC_AMT);//V_M_LOC_AMT
					cs.setString(16, V_CUR);//V_CUR
					cs.setString(17, V_S_PRC);//V_S_PRC
					cs.setString(18, V_S_LOC_PRC);//V_S_LOC_PRC
					cs.setString(19, V_S_AMT);//V_S_AMT
					cs.setString(20, V_S_LOC_AMT);//V_S_LOC_AMT
					cs.setString(21, V_DN_NO);//V_DN_NO
					cs.setString(22, V_DN_SEQ);//V_DN_SEQ
					cs.setString(23, V_MARGIN_AMT);//V_MARGIN_AMT
					cs.setString(24, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(26, "");//V_BL_DOC_NO
					cs.setString(27, "");//V_MVMT_SOJE_QTY
					cs.setString(28, V_MVMT_NO);//V_MVMT_NO
					cs.setString(29, "");//V_PARAM1
					cs.setString(30, "");//V_PARAM2
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				V_S_DN_MNTH = jsondata.get("S_DN_MNTH") == null || jsondata.get("S_DN_MNTH").equals("null")? "" : jsondata.get("S_DN_MNTH").toString().substring(0, 10);
				String V_M_PRC = jsondata.get("M_PRC") == null ? "" : jsondata.get("M_PRC").toString();
				String V_M_LOC_PRC = jsondata.get("M_LOC_PRC") == null ? "" : jsondata.get("M_LOC_PRC").toString();
				String V_M_AMT = jsondata.get("M_AMT") == null ? "" : jsondata.get("M_AMT").toString();
				String V_M_LOC_AMT = jsondata.get("M_LOC_AMT") == null ? "" : jsondata.get("M_LOC_AMT").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_S_PRC = jsondata.get("S_PRC") == null ? "" : jsondata.get("S_PRC").toString();
				String V_S_LOC_PRC = jsondata.get("S_LOC_PRC") == null ? "" : jsondata.get("S_LOC_PRC").toString();
				String V_S_AMT = jsondata.get("S_AMT") == null ? "" : jsondata.get("S_AMT").toString();
				String V_S_LOC_AMT = jsondata.get("S_LOC_AMT") == null ? "" : jsondata.get("S_LOC_AMT").toString();
				String V_DN_NO = jsondata.get("DN_NO") == null ? "" : jsondata.get("DN_NO").toString();
				String V_DN_SEQ = jsondata.get("DN_SEQ") == null ? "" : jsondata.get("DN_SEQ").toString();
				String V_MARGIN_AMT = jsondata.get("MARGIN_AMT") == null ? "" : jsondata.get("MARGIN_AMT").toString();
				String V_MVMT_NO = jsondata.get("MVMT_NO") == null ? "" : jsondata.get("MVMT_NO").toString();
				
				cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE			
				cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
				cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
				cs.setString(5, V_S_BP_NM);//V_S_BP_NM
				cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
				cs.setString(7, V_M_BP_NM);//V_M_BP_NM
				cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
				cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
				cs.setString(10, V_ITEM_NM);//V_ITEM_NM
				cs.setString(11, V_IV_TYPE);//V_IV_TYPE
				cs.setString(12, V_M_PRC);//V_M_PRC
				cs.setString(13, V_M_LOC_PRC);//V_M_LOC_PRC
				cs.setString(14, V_M_AMT);//V_M_AMT
				cs.setString(15, V_M_LOC_AMT);//V_M_LOC_AMT
				cs.setString(16, V_CUR);//V_CUR
				cs.setString(17, V_S_PRC);//V_S_PRC
				cs.setString(18, V_S_LOC_PRC);//V_S_LOC_PRC
				cs.setString(19, V_S_AMT);//V_S_AMT
				cs.setString(20, V_S_LOC_AMT);//V_S_LOC_AMT
				cs.setString(21, V_DN_NO);//V_DN_NO
				cs.setString(22, V_DN_SEQ);//V_DN_SEQ
				cs.setString(23, V_MARGIN_AMT);//V_MARGIN_AMT
				cs.setString(24, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(26, "");//V_BL_DOC_NO
				cs.setString(27, "");//V_MVMT_SOJE_QTY
				cs.setString(28, V_MVMT_NO);//V_MVMT_NO
				cs.setString(29, "");//V_PARAM1
				cs.setString(30, "");//V_PARAM2
				cs.executeQuery();
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		}
		
		else if (V_TYPE.equals("SYNC2")) {
			request.setCharacterEncoding("utf-8");

			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			String V_IN_NO2 = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					V_S_DN_MNTH = hashMap.get("S_DN_MNTH") == null || hashMap.get("S_DN_MNTH").equals("null")? "" : hashMap.get("S_DN_MNTH").toString().substring(0, 10);
					String V_M_PRC = hashMap.get("M_PRC") == null ? "" : hashMap.get("M_PRC").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_S_PRC = hashMap.get("S_PRC") == null ? "" : hashMap.get("S_PRC").toString();
					String V_MARGIN_AMT = hashMap.get("MARGIN_AMT") == null ? "" : hashMap.get("MARGIN_AMT").toString();
					String V_BL_DOC_NO = hashMap.get("BL_DOC_NO") == null ? "" : hashMap.get("BL_DOC_NO").toString();
					V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String V_MVMT_SOJE_QTY = hashMap.get("MVMT_SOJE_QTY") == null ? "" : hashMap.get("MVMT_SOJE_QTY").toString();
					String V_MVMT_NO = hashMap.get("MVMT_NO") == null ? "" : hashMap.get("MVMT_NO").toString();
					
					cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE			
					cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
					cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
					cs.setString(5, V_S_BP_NM);//V_S_BP_NM
					cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
					cs.setString(7, V_M_BP_NM);//V_M_BP_NM
					cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
					cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
					cs.setString(10, V_ITEM_NM);//V_ITEM_NM
					cs.setString(11, V_IV_TYPE);//V_IV_TYPE
					cs.setString(12, V_M_PRC);//V_M_PRC
					cs.setString(13, "");//V_M_LOC_PRC
					cs.setString(14, "");//V_M_AMT
					cs.setString(15, "");//V_M_LOC_AMT
					cs.setString(16, V_CUR);//V_CUR
					cs.setString(17, V_S_PRC);//V_S_PRC
					cs.setString(18, "");//V_S_LOC_PRC
					cs.setString(19, "");//V_S_AMT
					cs.setString(20, "");//V_S_LOC_AMT
					cs.setString(21, "");//V_DN_NO
					cs.setString(22, "");//V_DN_SEQ
					cs.setString(23, V_MARGIN_AMT);//V_MARGIN_AMT
					cs.setString(24, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(26, V_BL_DOC_NO);//V_BL_DOC_NO
					cs.setString(27, V_MVMT_SOJE_QTY);//V_MVMT_SOJE_QTY
					cs.setString(28, V_MVMT_NO);//V_MVMT_NO
					cs.setString(29, "");//V_PARAM1
					cs.setString(30, "");//V_PARAM2
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				V_S_DN_MNTH = jsondata.get("S_DN_MNTH") == null || jsondata.get("S_DN_MNTH").equals("null")? "" : jsondata.get("S_DN_MNTH").toString().substring(0, 10);
				String V_M_PRC = jsondata.get("M_PRC") == null ? "" : jsondata.get("M_PRC").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_S_PRC = jsondata.get("S_PRC") == null ? "" : jsondata.get("S_PRC").toString();
				String V_MARGIN_AMT = jsondata.get("MARGIN_AMT") == null ? "" : jsondata.get("MARGIN_AMT").toString();
				String V_BL_DOC_NO = jsondata.get("BL_DOC_NO") == null ? "" : jsondata.get("BL_DOC_NO").toString();
				V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String V_MVMT_SOJE_QTY = jsondata.get("MVMT_SOJE_QTY") == null ? "" : jsondata.get("MVMT_SOJE_QTY").toString();
				String V_MVMT_NO = jsondata.get("MVMT_NO") == null ? "" : jsondata.get("MVMT_NO").toString();
				
				cs = conn.prepareCall("call USP_003_S_B_BP_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE			
				cs.setString(3, V_IM_TYPE);//V_IM_TYPE			
				cs.setString(4, V_S_BP_CD);//V_S_BP_CD			
				cs.setString(5, V_S_BP_NM);//V_S_BP_NM
				cs.setString(6, V_M_BP_CD);//V_M_BP_CD			
				cs.setString(7, V_M_BP_NM);//V_M_BP_NM
				cs.setString(8, V_S_DN_MNTH);//V_S_DN_MNTH
				cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
				cs.setString(10, V_ITEM_NM);//V_ITEM_NM
				cs.setString(11, V_IV_TYPE);//V_IV_TYPE
				cs.setString(12, V_M_PRC);//V_M_PRC
				cs.setString(13, "");//V_M_LOC_PRC
				cs.setString(14, "");//V_M_AMT
				cs.setString(15, "");//V_M_LOC_AMT
				cs.setString(16, V_CUR);//V_CUR
				cs.setString(17, V_S_PRC);//V_S_PRC
				cs.setString(18, "");//V_S_LOC_PRC
				cs.setString(19, "");//V_S_AMT
				cs.setString(20, "");//V_S_LOC_AMT
				cs.setString(21, "");//V_DN_NO
				cs.setString(22, "");//V_DN_SEQ
				cs.setString(23, V_MARGIN_AMT);//V_MARGIN_AMT
				cs.setString(24, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(25, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(26, V_BL_DOC_NO);//V_BL_DOC_NO
				cs.setString(27, V_MVMT_SOJE_QTY);//V_MVMT_SOJE_QTY
				cs.setString(28, V_MVMT_NO);//V_MVMT_NO
				cs.setString(29, "");//V_PARAM1
				cs.setString(30, "");//V_PARAM2
				cs.executeQuery();
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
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


