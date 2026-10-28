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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_SO_NO = request.getParameter("V_SO_NO") == null ? "" : request.getParameter("V_SO_NO").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_SO_DT_FR = request.getParameter("V_SO_DT_FR") == null ? "" : request.getParameter("V_SO_DT_FR").toString().substring(0, 10);
		String V_SO_DT_TO = request.getParameter("V_SO_DT_TO") == null ? "" : request.getParameter("V_SO_DT_TO").toString().substring(0, 10);
		String V_SO_SEQ = request.getParameter("V_SO_SEQ") == null ? "" : request.getParameter("V_SO_SEQ");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		
		if (V_TYPE.equals("SH")) {
			cs = conn.prepareCall("call USP_003_S_SO_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE			
			cs.setString(3, V_SO_DT_FR);//V_SO_DT_FR			
			cs.setString(4, V_SO_DT_TO);//V_SO_DT_TO
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
			cs.setString(6, V_SO_NO);//V_SO_NO	
			cs.setString(7, "");//V_SO_SEQ	
			cs.setString(8, "");//V_MVMT_NO	
			cs.setString(9, "");//V_ITEM_CD	
			cs.setString(10, "");//V_DR_NO	
			cs.setString(11, "");//V_DR_DT	
			cs.setString(12, "");//V_DR_QTY	
			cs.setString(13, "");//V_PUR_NO	
			cs.setString(14, "");//V_PUR_BP_CD	
			cs.setString(15, "");//V_PUR_DT	
			cs.setString(16, "");//V_PUR_CUR	
			cs.setString(17, "");//V_PUR_XCHG_RT	
			cs.setString(18, "");//V_PUR_QTY	
			cs.setString(19, "");//V_PUR_PRC	
			cs.setString(20, "");//V_PUR_AMT	
			cs.setString(21, "");//V_PUR_LOC_AMT	
			cs.setString(22, "");//V_PUR_DLV_HOP_DT	
			cs.setString(23, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(25, "");//V_PO_TYPE	
			cs.setString(26, V_S_BP_NM);//V_S_BP_NM	
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(24);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("SO_NO", rs.getString("SO_NO"));
				subObject.put("SO_SEQ", rs.getString("SO_SEQ"));
				subObject.put("SO_DT", rs.getString("SO_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("SO_QTY", rs.getString("SO_QTY"));
				subObject.put("SO_PRC", rs.getString("SO_PRC"));
				subObject.put("SO_AMT", rs.getString("SO_AMT"));
				subObject.put("DN_REQ_QTY", rs.getString("DN_REQ_QTY"));
				subObject.put("PUR_QTY", rs.getString("PUR_QTY"));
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
		
		else if (V_TYPE.equals("SD1")) {
			cs = conn.prepareCall("call USP_003_S_SO_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE			
			cs.setString(3, "");//V_SO_DT_FR			
			cs.setString(4, "");//V_SO_DT_TO
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
			cs.setString(6, V_SO_NO);//V_SO_NO	
			cs.setString(7, V_SO_SEQ);//V_SO_SEQ	
			cs.setString(8, "");//V_MVMT_NO	
			cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
			cs.setString(10, "");//V_DR_NO	
			cs.setString(11, "");//V_DR_DT	
			cs.setString(12, "");//V_DR_QTY	
			cs.setString(13, "");//V_PUR_NO	
			cs.setString(14, "");//V_PUR_BP_CD	
			cs.setString(15, "");//V_PUR_DT	
			cs.setString(16, "");//V_PUR_CUR	
			cs.setString(17, "");//V_PUR_XCHG_RT	
			cs.setString(18, "");//V_PUR_QTY	
			cs.setString(19, "");//V_PUR_PRC	
			cs.setString(20, "");//V_PUR_AMT	
			cs.setString(21, "");//V_PUR_LOC_AMT	
			cs.setString(22, "");//V_PUR_DLV_HOP_DT	
			cs.setString(23, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(25, "");//V_PO_TYPE
			cs.setString(26, "");//V_S_BP_NM
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(24);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("LC_DOC_NO", rs.getString("LC_DOC_NO"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ST_QTY", rs.getString("ST_QTY"));
				subObject.put("MVMT_PRC", rs.getString("MVMT_PRC"));
				subObject.put("MVMT_NO", rs.getString("MVMT_NO"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("DD_QTY", rs.getString("DD_QTY"));
				subObject.put("DR_DT", rs.getString("DR_DT"));
				subObject.put("DR_QTY", rs.getString("DR_QTY"));
				subObject.put("DR_NO", rs.getString("DR_NO"));
				subObject.put("REF_DR_NO", rs.getString("REF_DR_NO"));
				subObject.put("REF_DR_SEQ", rs.getString("REF_DR_SEQ"));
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
		
		else if (V_TYPE.equals("DR_CF")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("V_DATA");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					String V_DR_DT = hashMap.get("DR_DT") == null ? "" : hashMap.get("DR_DT").toString().substring(0, 10);
					
					cs = conn.prepareCall("call USP_003_M_SO_TO_S_DR(?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, V_DR_DT);//V_DR_DT			
					cs.setString(4, V_SO_NO);//V_SO_NO			
					cs.setString(5, V_USR_ID);//V_USR_ID
					cs.executeQuery();
				}
			}
			else {
				JSONObject jsondata = JSONObject.fromObject(jsonData.substring(1,jsonData.length()-1));
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_DR_DT = jsondata.get("DR_DT") == null ? "" : jsondata.get("DR_DT").toString().substring(0, 10);
				
				cs = conn.prepareCall("call USP_003_M_SO_TO_S_DR(?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, V_DR_DT);//V_DR_DT			
				cs.setString(4, V_SO_NO);//V_SO_NO			
				cs.setString(5, V_USR_ID);//V_USR_ID
				cs.executeQuery();
			}
		}
			
		else if (V_TYPE.equals("PO_CF")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("V_DATA");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					
					cs = conn.prepareCall("call USP_003_M_PR_TO_PO_TOT_HSPF(?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_SO_NO);//V_SO_NO			
					cs.setString(4, V_USR_ID);//V_USR_ID
					cs.executeQuery();
				}
			}
			else {
				JSONObject jsondata = JSONObject.fromObject(jsonData.substring(1,jsonData.length()-1));
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				
				cs = conn.prepareCall("call USP_003_M_PR_TO_PO_TOT_HSPF(?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_SO_NO);//V_SO_NO			
				cs.setString(4, V_USR_ID);//V_USR_ID
				cs.executeQuery();
			}
		}	
		
		else if (V_TYPE.equals("SD2")) {
			cs = conn.prepareCall("call USP_003_S_SO_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE			
			cs.setString(3, "");//V_SO_DT_FR			
			cs.setString(4, "");//V_SO_DT_TO
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
			cs.setString(6, V_SO_NO);//V_SO_NO	
			cs.setString(7, V_SO_SEQ);//V_SO_SEQ	
			cs.setString(8, "");//V_MVMT_NO	
			cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
			cs.setString(10, "");//V_DR_NO	
			cs.setString(11, "");//V_DR_DT	
			cs.setString(12, "");//V_DR_QTY	
			cs.setString(13, "");//V_PUR_NO	
			cs.setString(14, "");//V_PUR_BP_CD	
			cs.setString(15, "");//V_PUR_DT	
			cs.setString(16, "");//V_PUR_CUR	
			cs.setString(17, "");//V_PUR_XCHG_RT	
			cs.setString(18, "");//V_PUR_QTY	
			cs.setString(19, "");//V_PUR_PRC	
			cs.setString(20, "");//V_PUR_AMT	
			cs.setString(21, "");//V_PUR_LOC_AMT	
			cs.setString(22, "");//V_PUR_DLV_HOP_DT	
			cs.setString(23, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(25, "");//V_PO_TYPE
			cs.setString(26, "");//V_S_BP_NM
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(24);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PUR_NO", rs.getString("PUR_NO"));
				subObject.put("PUR_DT", rs.getString("PUR_DT"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PUR_QTY", rs.getString("PUR_QTY"));
				subObject.put("PUR_PRC", rs.getString("PUR_PRC"));
				subObject.put("PUR_AMT", rs.getString("PUR_AMT"));
				subObject.put("PUR_CUR", rs.getString("PUR_CUR"));
				subObject.put("PUR_XCHG_RT", rs.getString("PUR_XCHG_RT"));
				subObject.put("PUR_LOC_AMT", rs.getString("PUR_LOC_AMT"));
				subObject.put("PUR_DLV_HOP_DT", rs.getString("PUR_DLV_HOP_DT"));
				subObject.put("PO_TYPE", rs.getString("PO_TYPE"));
				subObject.put("MAST_PO_NO", rs.getString("MAST_PO_NO"));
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
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString().toUpperCase();
					//V_SO_NO = hashMap.get("SO_NO") == null ? "" : hashMap.get("SO_NO").toString();
					//V_SO_SEQ = hashMap.get("SO_SEQ") == null ? "" : hashMap.get("SO_SEQ").toString();
					String V_MVMT_NO = hashMap.get("MVMT_NO") == null ? "" : hashMap.get("MVMT_NO").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					String V_DR_NO = hashMap.get("DR_NO") == null ? "" : hashMap.get("DR_NO").toString();
					String V_DR_DT = hashMap.get("DR_DT") == null ? "" : hashMap.get("DR_DT").toString().substring(0, 10);
					String V_DR_QTY = hashMap.get("DR_QTY") == null ? "" : hashMap.get("DR_QTY").toString();
					String V_PUR_NO = hashMap.get("PUR_NO") == null ? "" : hashMap.get("PUR_NO").toString();
					String V_PUR_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String V_PUR_DT = hashMap.get("PUR_DT") == null ? "" : hashMap.get("PUR_DT").toString().substring(0, 10);
					String V_PUR_CUR = hashMap.get("PUR_CUR") == null ? "" : hashMap.get("PUR_CUR").toString();
					String V_PUR_XCHG_RT = hashMap.get("PUR_XCHG_RT") == null ? "" : hashMap.get("PUR_XCHG_RT").toString();
					String V_PUR_QTY = hashMap.get("PUR_QTY") == null ? "" : hashMap.get("PUR_QTY").toString();
					String V_PUR_PRC = hashMap.get("PUR_PRC") == null ? "" : hashMap.get("PUR_PRC").toString();
					String V_PUR_AMT = hashMap.get("PUR_AMT") == null ? "" : hashMap.get("PUR_AMT").toString();
					String V_PUR_LOC_AMT = hashMap.get("PUR_LOC_AMT") == null ? "" : hashMap.get("PUR_LOC_AMT").toString();
					String V_PUR_DLV_HOP_DT = hashMap.get("PUR_DLV_HOP_DT") == null ? "" : hashMap.get("PUR_DLV_HOP_DT").toString().substring(0, 10);
					String V_PO_TYPE = hashMap.get("PO_TYPE") == null ? "" : hashMap.get("PO_TYPE").toString();

					cs = conn.prepareCall("call USP_003_S_SO_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE			
					cs.setString(3, V_SO_DT_FR);//V_SO_DT_FR			
					cs.setString(4, V_SO_DT_TO);//V_SO_DT_TO
					cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
					cs.setString(6, V_SO_NO);//V_SO_NO	
					cs.setString(7, V_SO_SEQ);//V_SO_SEQ	
					cs.setString(8, V_MVMT_NO);//V_MVMT_NO	
					cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
					cs.setString(10, V_DR_NO);//V_DR_NO	
					cs.setString(11, V_DR_DT);//V_DR_DT	
					cs.setString(12, V_DR_QTY);//V_DR_QTY	
					cs.setString(13, V_PUR_NO);//V_PUR_NO	
					cs.setString(14, V_PUR_BP_CD);//V_PUR_BP_CD	
					cs.setString(15, V_PUR_DT);//V_PUR_DT	
					cs.setString(16, V_PUR_CUR);//V_PUR_CUR	
					cs.setString(17, V_PUR_XCHG_RT);//V_PUR_XCHG_RT	
					cs.setString(18, V_PUR_QTY);//V_PUR_QTY	
					cs.setString(19, V_PUR_PRC);//V_PUR_PRC	
					cs.setString(20, V_PUR_AMT);//V_PUR_AMT	
					cs.setString(21, V_PUR_LOC_AMT);//V_PUR_LOC_AMT	
					cs.setString(22, V_PUR_DLV_HOP_DT);//V_PUR_DLV_HOP_DT	
					cs.setString(23, V_USR_ID);//V_USR_ID	
					cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(25, V_PO_TYPE);//V_PO_TYPE
					cs.setString(26, "");//V_S_BP_NM
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString().toUpperCase();
				//V_SO_NO = jsondata.get("SO_NO") == null ? "" : jsondata.get("SO_NO").toString();
				//V_SO_SEQ = jsondata.get("SO_SEQ") == null ? "" : jsondata.get("SO_SEQ").toString();
				String V_MVMT_NO = jsondata.get("MVMT_NO") == null ? "" : jsondata.get("MVMT_NO").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				String V_DR_NO = jsondata.get("DR_NO") == null ? "" : jsondata.get("DR_NO").toString();
				String V_DR_DT = jsondata.get("DR_DT") == null ? "" : jsondata.get("DR_DT").toString().substring(0, 10);
				String V_DR_QTY = jsondata.get("DR_QTY") == null ? "" : jsondata.get("DR_QTY").toString();
				String V_PUR_NO = jsondata.get("PUR_NO") == null ? "" : jsondata.get("PUR_NO").toString();
				String V_PUR_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String V_PUR_DT = jsondata.get("PUR_DT") == null ? "" : jsondata.get("PUR_DT").toString().substring(0, 10);
				String V_PUR_CUR = jsondata.get("PUR_CUR") == null ? "" : jsondata.get("PUR_CUR").toString();
				String V_PUR_XCHG_RT = jsondata.get("PUR_XCHG_RT") == null ? "" : jsondata.get("PUR_XCHG_RT").toString();
				String V_PUR_QTY = jsondata.get("PUR_QTY") == null ? "" : jsondata.get("PUR_QTY").toString();
				String V_PUR_PRC = jsondata.get("PUR_PRC") == null ? "" : jsondata.get("PUR_PRC").toString();
				String V_PUR_AMT = jsondata.get("PUR_AMT") == null ? "" : jsondata.get("PUR_AMT").toString();
				String V_PUR_LOC_AMT = jsondata.get("PUR_LOC_AMT") == null ? "" : jsondata.get("PUR_LOC_AMT").toString();
				String V_PUR_DLV_HOP_DT = jsondata.get("PUR_DLV_HOP_DT") == null ? "" : jsondata.get("PUR_DLV_HOP_DT").toString().substring(0, 10);
				String V_PO_TYPE = jsondata.get("PO_TYPE") == null ? "" : jsondata.get("PO_TYPE").toString();

				cs = conn.prepareCall("call USP_003_S_SO_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE			
				cs.setString(3, V_SO_DT_FR);//V_SO_DT_FR			
				cs.setString(4, V_SO_DT_TO);//V_SO_DT_TO
				cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
				cs.setString(6, V_SO_NO);//V_SO_NO	
				cs.setString(7, V_SO_SEQ);//V_SO_SEQ	
				cs.setString(8, V_MVMT_NO);//V_MVMT_NO	
				cs.setString(9, V_ITEM_CD);//V_ITEM_CD	
				cs.setString(10, V_DR_NO);//V_DR_NO	
				cs.setString(11, V_DR_DT);//V_DR_DT	
				cs.setString(12, V_DR_QTY);//V_DR_QTY	
				cs.setString(13, V_PUR_NO);//V_PUR_NO	
				cs.setString(14, V_PUR_BP_CD);//V_PUR_BP_CD	
				cs.setString(15, V_PUR_DT);//V_PUR_DT	
				cs.setString(16, V_PUR_CUR);//V_PUR_CUR	
				cs.setString(17, V_PUR_XCHG_RT);//V_PUR_XCHG_RT	
				cs.setString(18, V_PUR_QTY);//V_PUR_QTY	
				cs.setString(19, V_PUR_PRC);//V_PUR_PRC	
				cs.setString(20, V_PUR_AMT);//V_PUR_AMT	
				cs.setString(21, V_PUR_LOC_AMT);//V_PUR_LOC_AMT	
				cs.setString(22, V_PUR_DLV_HOP_DT);//V_PUR_DLV_HOP_DT	
				cs.setString(23, V_USR_ID);//V_USR_ID	
				cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(25, V_PO_TYPE);//V_PO_TYPE
				cs.setString(26, "");//V_S_BP_NM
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


