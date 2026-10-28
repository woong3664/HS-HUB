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
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>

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
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").replace("-", "").substring(0, 6);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_IV_BP_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM			
			cs.setString(4, V_BP_CD);//V_BP_CD			
			cs.setString(5, V_ITEM_CD);//V_ITEM_CD 			
			cs.setString(6, V_ITEM_NM);//V_ITEM_NM
			cs.setString(7, "");//V_QTY
			cs.setString(8, "");//V_XCH_RATE
			cs.setString(9, "");//V_DOC_PRC
			cs.setString(10, "");//V_PRICE
			cs.setString(11, "");//V_LOC_AMT
			cs.setString(12, "");//V_VAT_AMT
			cs.setString(13, "");//V_GR_REMARK
			cs.setString(14, "");//V_REMARK
			cs.setString(15, "");//V_TMP1
			cs.setString(16, "");//V_TMP2
			cs.setString(17, "");//V_TMP3 
			cs.setString(18, "");//V_TMP4 
			cs.setString(19, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BP_ITEM_NM", rs.getString("BP_ITEM_NM"));
				subObject.put("ITEM_SEQ", rs.getString("ITEM_SEQ"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("DOC_PRC", rs.getString("DOC_PRC"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("VAT_AMT", rs.getString("VAT_AMT"));
				subObject.put("GR_REMARK", rs.getString("GR_REMARK"));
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
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_ITEM_SEQ = hashMap.get("ITEM_SEQ") == null ? "" : hashMap.get("ITEM_SEQ").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
					String V_XCH_RATE = hashMap.get("XCH_RATE") == null ? "" : hashMap.get("XCH_RATE").toString();
					String V_DOC_PRC = hashMap.get("DOC_PRC") == null ? "" : hashMap.get("DOC_PRC").toString();
					String V_PRICE = hashMap.get("PRICE") == null ? "" : hashMap.get("PRICE").toString();
					String V_LOC_AMT = hashMap.get("LOC_AMT") == null ? "" : hashMap.get("LOC_AMT").toString();
					String V_VAT_AMT = hashMap.get("VAT_AMT") == null ? "" : hashMap.get("VAT_AMT").toString();
					String V_GR_REMARK = hashMap.get("GR_REMARK") == null ? "" : hashMap.get("GR_REMARK").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_003_M_IV_BP_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM			
					cs.setString(4, V_BP_CD);//V_BP_CD			
					cs.setString(5, V_ITEM_CD);//V_ITEM_CD 			
					cs.setString(6, V_ITEM_NM);//V_ITEM_NM
					cs.setString(7, V_QTY);//V_QTY
					cs.setString(8, V_XCH_RATE);//V_XCH_RATE
					cs.setString(9, V_DOC_PRC);//V_DOC_PRC
					cs.setString(10, V_PRICE);//V_PRICE
					cs.setString(11, V_LOC_AMT);//V_LOC_AMT
					cs.setString(12, V_VAT_AMT);//V_VAT_AMT
					cs.setString(13, V_GR_REMARK);//V_GR_REMARK
					cs.setString(14, V_REMARK);//V_REMARK
					cs.setString(15, V_ITEM_SEQ);//V_ITEM_SEQ
					cs.setString(16, "");//V_TMP2
					cs.setString(17, "");//V_TMP3 
					cs.setString(18, "");//V_TMP4 
					cs.setString(19, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
 
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_ITEM_SEQ = jsondata.get("ITEM_SEQ") == null ? "" : jsondata.get("ITEM_SEQ").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				String V_XCH_RATE = jsondata.get("XCH_RATE") == null ? "" : jsondata.get("XCH_RATE").toString();
				String V_DOC_PRC = jsondata.get("DOC_PRC") == null ? "" : jsondata.get("DOC_PRC").toString();
				String V_PRICE = jsondata.get("PRICE") == null ? "" : jsondata.get("PRICE").toString();
				String V_LOC_AMT = jsondata.get("LOC_AMT") == null ? "" : jsondata.get("LOC_AMT").toString();
				String V_VAT_AMT = jsondata.get("VAT_AMT") == null ? "" : jsondata.get("VAT_AMT").toString();
				String V_GR_REMARK = jsondata.get("GR_REMARK") == null ? "" : jsondata.get("GR_REMARK").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				
				cs = conn.prepareCall("call USP_003_M_IV_BP_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM			
				cs.setString(4, V_BP_CD);//V_BP_CD			
				cs.setString(5, V_ITEM_CD);//V_ITEM_CD 			
				cs.setString(6, V_ITEM_NM);//V_ITEM_NM
				cs.setString(7, V_QTY);//V_QTY
				cs.setString(8, V_XCH_RATE);//V_XCH_RATE
				cs.setString(9, V_DOC_PRC);//V_DOC_PRC
				cs.setString(10, V_PRICE);//V_PRICE
				cs.setString(11, V_LOC_AMT);//V_LOC_AMT
				cs.setString(12, V_VAT_AMT);//V_VAT_AMT
				cs.setString(13, V_GR_REMARK);//V_GR_REMARK
				cs.setString(14, V_REMARK);//V_REMARK
				cs.setString(15, V_ITEM_SEQ);//V_ITEM_SEQ
				cs.setString(16, "");//V_TMP2
				cs.setString(17, "");//V_TMP3 
				cs.setString(18, "");//V_TMP4 
				cs.setString(19, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}

		} else if (V_TYPE.equals("ITEM")) {
			cs = conn.prepareCall("call USP_003_M_IV_BP_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM			
			cs.setString(4, V_BP_CD);//V_BP_CD			
			cs.setString(5, "");//V_ITEM_CD 			
			cs.setString(6, "");//V_ITEM_NM
			cs.setString(7, "");//V_QTY
			cs.setString(8, "");//V_XCH_RATE
			cs.setString(9, "");//V_DOC_PRC
			cs.setString(10, "");//V_PRICE
			cs.setString(11, "");//V_LOC_AMT
			cs.setString(12, "");//V_VAT_AMT
			cs.setString(13, "");//V_GR_REMARK
			cs.setString(14, "");//V_REMARK
			cs.setString(15, "");//V_TMP1
			cs.setString(16, "");//V_TMP2
			cs.setString(17, "");//V_TMP3 
			cs.setString(18, "");//V_TMP4 
			cs.setString(19, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(20, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(20);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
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


