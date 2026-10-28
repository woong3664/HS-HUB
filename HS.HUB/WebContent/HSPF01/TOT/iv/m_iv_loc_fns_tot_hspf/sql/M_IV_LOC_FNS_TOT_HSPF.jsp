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
<%@ page import="java.net.*"%>
<%@ page import="java.io.*"%>
<%@ page import="java.lang.reflect.InvocationTargetException"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.*"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>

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
// 		String V_MVMT_DT_FR = request.getParameter("V_MVMT_DT_FR") == null ? "" : request.getParameter("V_MVMT_DT_FR").toUpperCase().substring(0, 10);
// 		String V_MVMT_DT_TO = request.getParameter("V_MVMT_DT_TO") == null ? "" : request.getParameter("V_MVMT_DT_TO").toUpperCase().substring(0, 10);
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").replace("-", "").substring(0, 6);
		String V_IV_TYPE = request.getParameter("V_IV_TYPE") == null ? "" : request.getParameter("V_IV_TYPE").toUpperCase();
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_M_BP_CD);//V_BP_CD 
			cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RATE 
			cs.setString(10, "");//V_PRICE 
			cs.setString(11, "");//V_LOC_AMT 
			cs.setString(12, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, "");//V_TMP1 
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_IV_SEQ
			cs.setString(17, "");//V_OLD_IV_SEQ
			cs.setString(18, "");//V_FNS_NO
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("DOC_PRC", rs.getString("DOC_PRC"));
				subObject.put("IV_PRC", rs.getString("IV_PRC"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("PO_USR_NM", rs.getString("PO_USR_NM"));
				subObject.put("IV_YN", rs.getString("IV_YN"));
				subObject.put("ELEC_DT", rs.getString("ELEC_DT"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("OLD_REMARK", rs.getString("REMARK"));
				subObject.put("IV_SEQ", rs.getString("IV_SEQ"));
				subObject.put("OLD_IV_SEQ", rs.getString("IV_SEQ"));
				
// 				subObject.put("BP_ITEM_NM", rs.getString("BP_ITEM_NM"));
				subObject.put("BP_QTY", rs.getString("BP_QTY"));
				subObject.put("BP_PRC", rs.getString("BP_PRC"));
				subObject.put("BP_LOC_AMT", rs.getString("BP_LOC_AMT"));
				subObject.put("BP_VAT_AMT", rs.getString("BP_VAT_AMT"));
				subObject.put("BP_GR_REMARK", rs.getString("BP_GR_REMARK"));
				subObject.put("QTY_YN", rs.getString("QTY_YN"));
				subObject.put("PRC_YN", rs.getString("PRC_YN"));
				subObject.put("MAIL_ADDR", rs.getString("MAIL_ADDR"));
				subObject.put("MAIL_ADDR2", rs.getString("MAIL_ADDR2"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("FNS_YN", rs.getString("FNS_YN"));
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
				cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_M_BP_CD);//V_BP_CD 
				cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD
				cs.setString(7, V_ITEM_NM);//V_ITEM_NM
				cs.setString(8, "");//V_CUR
				cs.setString(9, "");//V_XCH_RATE 
				cs.setString(10, "");//V_PRICE 
				cs.setString(11, "");//V_LOC_AMT 
				cs.setString(12, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, "");//V_TMP1 
				cs.setString(15, "");//V_TMP2
				cs.setString(16, "");//V_IV_SEQ
				cs.setString(17, "");//V_OLD_IV_SEQ
				cs.setString(18, "");//V_FNS_NO
				cs.executeQuery();
				
				rs = (ResultSet) cs.getObject(13);
				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("YYYYMM", rs.getString("YYYYMM"));
					subObject.put("BP_CD", rs.getString("BP_CD"));
					subObject.put("BP_NM", rs.getString("BP_NM"));
					subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
					subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
					subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
					subObject.put("CUR", rs.getString("CUR"));
// 					subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
					subObject.put("QTY", rs.getString("QTY"));
					subObject.put("RET_QTY", rs.getString("RET_QTY"));
					subObject.put("DN_PRC", rs.getString("DN_PRC"));
					subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
					subObject.put("DN_USR_NM", rs.getString("DN_USR_NM"));
					subObject.put("REMARK", rs.getString("REMARK"));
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
			cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_M_BP_CD);//V_BP_CD 
			cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RATE 
			cs.setString(10, "");//V_PRICE 
			cs.setString(11, "");//V_LOC_AMT 
			cs.setString(12, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, "");//V_TMP1 
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_IV_SEQ
			cs.setString(17, "");//V_OLD_IV_SEQ
			cs.setString(18, "");//V_FNS_NO
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("VAT_AMT", rs.getString("VAT_AMT"));
				subObject.put("BP_LOC_AMT", rs.getString("BP_LOC_AMT"));
				subObject.put("BP_VAT_AMT", rs.getString("BP_VAT_AMT"));
				subObject.put("ELEC_DT", rs.getString("ELEC_DT"));
				subObject.put("AMT_YN", rs.getString("AMT_YN"));
				subObject.put("IV_NO", rs.getString("IV_NO"));
				subObject.put("FNS_NO", rs.getString("FNS_NO"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

	} else if (V_TYPE.equals("BP_S")) {
			cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_BP_CD 
			cs.setString(5, "");//V_IV_TYPE 
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_ITEM_NM
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RATE 
			cs.setString(10, "");//V_PRICE 
			cs.setString(11, "");//V_LOC_AMT 
			cs.setString(12, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, "");//V_TMP1 
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_IV_SEQ
			cs.setString(17, "");//V_OLD_IV_SEQ
			cs.setString(18, "");//V_FNS_NO
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("USR_ID", rs.getString("USR_ID"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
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
			String V_FNS_NO = "";
			String V_OLD_BP_CD = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_IV_TYPE = hashMap.get("IV_TYPE") == null ? "" : hashMap.get("IV_TYPE").toString();
					String V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_PRICE = hashMap.get("IV_PRC") == null ? "" : hashMap.get("IV_PRC").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
// 					String V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					String V_OLD_REMARK = hashMap.get("OLD_REMARK") == null ? "" : hashMap.get("OLD_REMARK").toString();
					String V_IV_SEQ = hashMap.get("IV_SEQ") == null ? "" : hashMap.get("IV_SEQ").toString();
					String V_OLD_IV_SEQ = hashMap.get("OLD_IV_SEQ") == null ? "" : hashMap.get("OLD_IV_SEQ").toString();
					
					if ((V_TYPE.equals("FNS") && i == 0) || (V_TYPE.equals("FNS") && !V_BP_CD.equals(V_OLD_BP_CD))) {
						V_OLD_BP_CD = V_BP_CD;
						
						cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID 		
						cs.setString(2, "FI");//V_TYPE
						cs.setString(3, "");//V_YYYYMM
						cs.setString(4, "");//V_BP_CD 
						cs.setString(5, "");//V_IV_TYPE 
						cs.setString(6, "");//V_ITEM_CD
						cs.setString(7, "");//V_ITEM_NM
						cs.setString(8, "");//V_CUR
						cs.setString(9, "");//V_XCH_RATE 
						cs.setString(10, "");//V_PRICE 
						cs.setString(11, "");//V_LOC_AMT 
						cs.setString(12, V_USR_ID);//V_USR_ID 
						cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(14, "");//V_REMARK 
						cs.setString(15, "");//V_OLD_REMARK
						cs.setString(16, "");//V_IV_SEQ
						cs.setString(17, "");//V_OLD_IV_SEQ
						cs.setString(18, "");//V_FNS_NO
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(13);
						while (rs.next()) {
							V_FNS_NO = rs.getString("FNS_NO");
						}
					}

					cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, V_CUR);//V_CUR
					cs.setString(9, "");//V_XCH_RATE 
					cs.setString(10, V_PRICE);//V_PRICE 
					cs.setString(11, "");//V_LOC_AMT 
					cs.setString(12, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_REMARK);//V_REMARK 
					cs.setString(15, V_OLD_REMARK);//V_OLD_REMARK
					cs.setString(16, V_IV_SEQ);//V_IV_SEQ
					cs.setString(17, V_OLD_IV_SEQ);//V_OLD_IV_SEQ
					cs.setString(18, V_FNS_NO);//V_FNS_NO
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_IV_TYPE = jsondata.get("IV_TYPE") == null ? "" : jsondata.get("IV_TYPE").toString();
				String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_PRICE = jsondata.get("IV_PRC") == null ? "" : jsondata.get("IV_PRC").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
// 				String V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				String V_OLD_REMARK = jsondata.get("OLD_REMARK") == null ? "" : jsondata.get("OLD_REMARK").toString();
				String V_IV_SEQ = jsondata.get("IV_SEQ") == null ? "" : jsondata.get("IV_SEQ").toString();
				String V_OLD_IV_SEQ = jsondata.get("OLD_IV_SEQ") == null ? "" : jsondata.get("OLD_IV_SEQ").toString();
				
				if (V_TYPE.equals("FNS")) {
					cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, "FI");//V_TYPE
					cs.setString(3, "");//V_YYYYMM
					cs.setString(4, "");//V_BP_CD 
					cs.setString(5, "");//V_IV_TYPE 
					cs.setString(6, "");//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, "");//V_CUR
					cs.setString(9, "");//V_XCH_RATE 
					cs.setString(10, "");//V_PRICE 
					cs.setString(11, "");//V_LOC_AMT 
					cs.setString(12, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, "");//V_REMARK 
					cs.setString(15, "");//V_OLD_REMARK
					cs.setString(16, "");//V_IV_SEQ
					cs.setString(17, "");//V_OLD_IV_SEQ
					cs.setString(18, "");//V_FNS_NO
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(13);
					while (rs.next()) {
						V_FNS_NO = rs.getString("FNS_NO");
					}
				}

				cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, V_CUR);//V_CUR
				cs.setString(9, "");//V_XCH_RATE 
				cs.setString(10, V_PRICE);//V_PRICE 
				cs.setString(11, "");//V_LOC_AMT 
				cs.setString(12, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, V_REMARK);//V_REMARK 
				cs.setString(15, V_OLD_REMARK);//V_OLD_REMARK
				cs.setString(16, V_IV_SEQ);//V_IV_SEQ
				cs.setString(17, V_OLD_IV_SEQ);//V_OLD_IV_SEQ
				cs.setString(18, V_FNS_NO);//V_FNS_NO
				cs.executeQuery();
			}
			
		} else if (V_TYPE.equals("SYNC2")) {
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
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_PRICE = hashMap.get("DN_PRC") == null ? "" : hashMap.get("DN_PRC").toString();
					String V_CUR = hashMap.get("CUR") == null ? "" : hashMap.get("CUR").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, V_CUR);//V_CUR
					cs.setString(9, "");//V_XCH_RATE 
					cs.setString(10, V_PRICE);//V_PRICE 
					cs.setString(11, "");//V_LOC_AMT 
					cs.setString(12, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_REMARK);//V_REMARK 
					cs.setString(15, "");//V_TMP2
					cs.setString(16, "");//V_IV_SEQ
					cs.setString(17, "");//V_OLD_IV_SEQ
					cs.setString(18, "");//V_FNS_NO
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_PRICE = jsondata.get("DN_PRC") == null ? "" : jsondata.get("DN_PRC").toString();
				String V_CUR = jsondata.get("CUR") == null ? "" : jsondata.get("CUR").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
				cs.setString(6, V_ITEM_CD);//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, V_CUR);//V_CUR
				cs.setString(9, "");//V_XCH_RATE 
				cs.setString(10, V_PRICE);//V_PRICE 
				cs.setString(11, "");//V_LOC_AMT 
				cs.setString(12, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, V_REMARK);//V_REMARK 
				cs.setString(15, "");//V_TMP2
				cs.setString(16, "");//V_IV_SEQ
				cs.setString(17, "");//V_OLD_IV_SEQ
				cs.setString(18, "");//V_FNS_NO
				cs.executeQuery();
			}
			
		} else if (V_TYPE.equals("SYNC3")) {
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
					String V_FNS_NO = hashMap.get("FNS_NO") == null ? "" : hashMap.get("FNS_NO").toString();
					String V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_ELEC_DT = hashMap.get("ELEC_DT") == null ? "" : hashMap.get("ELEC_DT").toString().substring(0, 10);

					cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_ELEC_DT);//V_YYYYMM
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, "");//V_IV_TYPE 
					cs.setString(6, "");//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, "");//V_CUR
					cs.setString(9, "");//V_XCH_RATE 
					cs.setString(10, "");//V_PRICE 
					cs.setString(11, "");//V_LOC_AMT 
					cs.setString(12, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, "");//V_REMARK 
					cs.setString(15, "");//V_TMP2
					cs.setString(16, "");//V_IV_SEQ
					cs.setString(17, "");//V_OLD_IV_SEQ
					cs.setString(18, V_FNS_NO);//V_FNS_NO
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_FNS_NO = jsondata.get("FNS_NO") == null ? "" : jsondata.get("FNS_NO").toString();
				String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_ELEC_DT = jsondata.get("ELEC_DT") == null ? "" : jsondata.get("ELEC_DT").toString().substring(0, 10);

				cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_ELEC_DT);//V_YYYYMM
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, "");//V_IV_TYPE 
				cs.setString(6, "");//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, "");//V_CUR
				cs.setString(9, "");//V_XCH_RATE 
				cs.setString(10, "");//V_PRICE 
				cs.setString(11, "");//V_LOC_AMT 
				cs.setString(12, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, "");//V_REMARK 
				cs.setString(15, "");//V_TMP2
				cs.setString(16, "");//V_IV_SEQ
				cs.setString(17, "");//V_OLD_IV_SEQ
				cs.setString(18, V_FNS_NO);//V_FNS_NO
				cs.executeQuery();
			}
			
		} else if (V_TYPE.equals("SYNC4")) {
			
			String U_TYPE = request.getParameter("U_TYPE") == null ? "" : request.getParameter("U_TYPE");
			
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			/*애니링크 시작*/
			JSONObject anyObject = new JSONObject();
			JSONArray anyArray = new JSONArray();
			JSONObject anySubObject = new JSONObject();
			
			URL url = null;
			if (U_TYPE.equals("I")) { //확정
				url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_insert");
			} else if (U_TYPE.equals("D")) { //확정취소
				url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_cancel");
			}

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String V_IV_NO = hashMap.get("IV_NO") == null ? "" : hashMap.get("IV_NO").toString();

					cs = conn.prepareCall("call USP_003_A_TEMP_IV_FR_TOT(?,?,?,?,?)");

					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_IV_NO);//V_BL_NO
					cs.setString(4, V_USR_ID);//V_BL_SEQ
					cs.registerOutParameter(5, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(5);

					String V_TEMP_GL_NO = "";
					if (rs.next()) {
						V_TEMP_GL_NO = rs.getString("V_TEMP_GL_NO");
					}

					if (V_TEMP_GL_NO.contains("TG")) {
						anySubObject = new JSONObject();
						anySubObject.put("V_TEMP_GL_NO", V_TEMP_GL_NO);
						anySubObject.put("V_USR_ID", V_USR_ID);
						anySubObject.put("V_DB_ID", "sa");
						anySubObject.put("V_DB_PW", "hsnadmin");

						anyArray.add(anySubObject);
					}
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_IV_NO = jsondata.get("IV_NO") == null ? "" : jsondata.get("IV_NO").toString();

				cs = conn.prepareCall("call USP_003_A_TEMP_IV_FR_TOT(?,?,?,?,?)");

				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_IV_NO);//V_BL_NO
				cs.setString(4, V_USR_ID);//V_BL_SEQ
				cs.registerOutParameter(5, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				rs = (ResultSet) cs.getObject(5);

				String V_TEMP_GL_NO = "";
				if (rs.next()) {
					V_TEMP_GL_NO = rs.getString("V_TEMP_GL_NO");
				}

				if (V_TEMP_GL_NO.contains("TG")) {
					anySubObject = new JSONObject();
					anySubObject.put("V_TEMP_GL_NO", V_TEMP_GL_NO);
					anySubObject.put("V_USR_ID", V_USR_ID);
					anySubObject.put("V_DB_ID", "sa");
					anySubObject.put("V_DB_PW", "hsnadmin");

					anyArray.add(anySubObject);
				}
			}
			
			anyObject.put("data", anyArray);
 			String parameter = anyObject + "";

 			URLConnection con = url.openConnection();
 			con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
 			con.setDoOutput(true);

 			OutputStreamWriter wr = new OutputStreamWriter(con.getOutputStream());
 			wr.write(parameter);
 			wr.flush();

 			BufferedReader rd = null;

 			rd = new BufferedReader(new InputStreamReader(con.getInputStream(), "UTF-8"));
 			String line = null;
 			String result = null;
 			while ((line = rd.readLine()) != null) {
 				result = URLDecoder.decode(line, "UTF-8");
 			}

 			response.setContentType("text/plain; charset=UTF-8");
 			PrintWriter pw = response.getWriter();
 			pw.print(result);
 			pw.flush();
 			pw.close();
			
		} else if (V_TYPE.equals("BP_SYNC")) {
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
					String V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();

					cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_YYYYMM
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, "");//V_IV_TYPE 
					cs.setString(6, "");//V_ITEM_CD
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, "");//V_CUR
					cs.setString(9, "");//V_XCH_RATE 
					cs.setString(10, "");//V_PRICE 
					cs.setString(11, "");//V_LOC_AMT 
					cs.setString(12, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, "");//V_TMP1 
					cs.setString(15, "");//V_TMP2
					cs.setString(16, "");//V_IV_SEQ
					cs.setString(17, "");//V_OLD_IV_SEQ
					cs.setString(18, "");//V_FNS_NO
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();

				cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_YYYYMM
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, "");//V_IV_TYPE 
				cs.setString(6, "");//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, "");//V_CUR
				cs.setString(9, "");//V_XCH_RATE 
				cs.setString(10, "");//V_PRICE 
				cs.setString(11, "");//V_LOC_AMT 
				cs.setString(12, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, "");//V_TMP1 
				cs.setString(15, "");//V_TMP2
				cs.setString(16, "");//V_IV_SEQ
				cs.setString(17, "");//V_OLD_IV_SEQ
				cs.setString(18, "");//V_FNS_NO
				cs.executeQuery();
			}
			
		} else if (V_TYPE.equals("S1E")) {
			cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_M_BP_CD);//V_BP_CD 
			cs.setString(5, V_IV_TYPE);//V_IV_TYPE 
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RATE 
			cs.setString(10, "");//V_PRICE 
			cs.setString(11, "");//V_LOC_AMT 
			cs.setString(12, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, "");//V_TMP1 
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_IV_SEQ
			cs.setString(17, "");//V_OLD_IV_SEQ
			cs.setString(18, "");//V_FNS_NO
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("BP_QTY", rs.getString("BP_QTY"));
				subObject.put("QTY_YN", rs.getString("QTY_YN"));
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


