<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="org.json.simple.parser.JSONParser"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.net.*"%>
<%@page import="java.io.*"%>
<%@page import="java.lang.reflect.InvocationTargetException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Properties"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null || request.getParameter("V_YYYYMM").equals("") ? "" : request.getParameter("V_YYYYMM").replace("-", "").substring(0, 6);
		String V_S_TYPE = request.getParameter("V_S_TYPE") == null ? "" : request.getParameter("V_S_TYPE").toUpperCase();
		String V_BEF_XCH_RATE = request.getParameter("V_BEF_XCH_RATE") == null ? "" : request.getParameter("V_BEF_XCH_RATE");
		String V_DC_ADJ_PRC = request.getParameter("V_DC_ADJ_PRC") == null ? "" : request.getParameter("V_DC_ADJ_PRC");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_M_CA_NO = request.getParameter("V_M_CA_NO") == null ? "" : request.getParameter("V_M_CA_NO");
		String V_S_CA_NO = request.getParameter("V_S_CA_NO") == null ? "" : request.getParameter("V_S_CA_NO");
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_S_TYPE);//V_S_TYPE
			cs.setString(5, V_BP_CD);//V_BP_CD
			cs.setString(6, V_BEF_XCH_RATE);//V_BEF_XCH_RATE
			cs.setString(7, V_DC_ADJ_PRC);//V_DC_ADJ_PRC
			cs.setString(8, "");//V_CA_NO
			cs.setString(9, "");//V_CA_SEQ
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_BASE_PRC
			cs.setString(12, "");//V_BEF_LC_LOC_PRC
			cs.setString(13, "");//V_REMARK
			cs.setString(14, "");//V_PARAM1
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, "");//V_PARAM3
			cs.setString(17, "");//V_PARAM4
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(19);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CA_NO", rs.getString("CA_NO"));
				subObject.put("CA_SEQ", rs.getString("CA_SEQ"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("S_TYPE", rs.getString("S_TYPE"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_NM", rs.getString("BP_ITEM_NM"));
				subObject.put("PACK_UNIT", rs.getString("PACK_UNIT"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("DC_ADJ_PRC", rs.getString("DC_ADJ_PRC"));
				subObject.put("BASE_PRC", rs.getString("BASE_PRC"));
				subObject.put("BEF_XCH_RATE", rs.getString("BEF_XCH_RATE"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("DOC_PRC", rs.getString("DOC_PRC"));
				subObject.put("BASE_DC_PRC", rs.getString("BASE_DC_PRC"));
				subObject.put("PACK_DC_PRC", rs.getString("PACK_DC_PRC"));
				subObject.put("BEF_LC_DOC_PRC", rs.getString("BEF_LC_DOC_PRC"));
				subObject.put("BEF_LC_LOC_PRC", rs.getString("BEF_LC_LOC_PRC"));
				subObject.put("ADJ_PRC", rs.getString("ADJ_PRC"));
				subObject.put("QTY_DC_PRC", rs.getString("QTY_DC_PRC"));
				subObject.put("CLAIM_PRC", rs.getString("CLAIM_PRC"));
				subObject.put("LC_DOC_PRC", rs.getString("LC_DOC_PRC"));
				subObject.put("LC_LOC_PRC", rs.getString("LC_LOC_PRC"));
				subObject.put("QTY_DC_AMT", rs.getString("QTY_DC_AMT"));
				subObject.put("MARGIN", rs.getString("MARGIN"));
				subObject.put("PROFIT_RATE", rs.getString("PROFIT_RATE"));
				subObject.put("SOJE_DOC_PRC", rs.getString("SOJE_DOC_PRC"));
				subObject.put("LOC_PRC", rs.getString("LOC_PRC"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("END_PRC", rs.getString("END_PRC"));
				subObject.put("LC_FIX_YN", rs.getString("LC_FIX_YN"));
				subObject.put("OCI_DC_PRC", rs.getString("OCI_DC_PRC"));
				subObject.put("NETW_PRC", rs.getString("NETW_PRC"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("HS")) {
			cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_S_TYPE);//V_S_TYPE
			cs.setString(5, V_BP_CD);//V_BP_CD
			cs.setString(6, "");//V_BEF_XCH_RATE
			cs.setString(7, "");//V_DC_ADJ_PRC
			cs.setString(8, "");//V_CA_NO
			cs.setString(9, "");//V_CA_SEQ
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_BASE_PRC
			cs.setString(12, "");//V_BEF_LC_LOC_PRC
			cs.setString(13, "");//V_REMARK
			cs.setString(14, "");//V_PARAM1
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, "");//V_PARAM3
			cs.setString(17, "");//V_PARAM4
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(19);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("TOT_QTY", rs.getString("TOT_QTY"));
				subObject.put("TOT_EXT_QTY", rs.getString("TOT_EXT_QTY"));
				subObject.put("N550_EXT_QTY", rs.getString("N550_EXT_QTY"));
				subObject.put("QTY_CALC_DOC_AMT", rs.getString("QTY_CALC_DOC_AMT"));
				subObject.put("QTY_CALC_LOC_AMT", rs.getString("QTY_CALC_LOC_AMT"));
				if (V_S_TYPE.equals("M")) {
					subObject.put("DC_ADJ_PRC", rs.getString("DC_ADJ_PRC"));
					subObject.put("EXT_CALC_DOC_AMT", rs.getString("EXT_CALC_DOC_AMT"));
					subObject.put("EXT_CALC_LOC_AMT", rs.getString("EXT_CALC_LOC_AMT"));
				}
				subObject.put("CA_NO", rs.getString("CA_NO"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("C")) {
			cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, V_S_TYPE);//V_S_TYPE
			cs.setString(5, V_BP_CD);//V_BP_CD
			cs.setString(6, V_BEF_XCH_RATE);//V_BEF_XCH_RATE
			cs.setString(7, V_DC_ADJ_PRC);//V_DC_ADJ_PRC
			cs.setString(8, "");//V_CA_NO
			cs.setString(9, "");//V_CA_SEQ
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_BASE_PRC
			cs.setString(12, "");//V_BEF_LC_LOC_PRC
			cs.setString(13, "");//V_REMARK
			cs.setString(14, "");//V_PARAM1
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, "");//V_PARAM3
			cs.setString(17, "");//V_PARAM4
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("UH")) {
			cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_S_TYPE
			cs.setString(5, "");//V_BP_CD
			cs.setString(6, "");//V_BEF_XCH_RATE
			cs.setString(7, V_DC_ADJ_PRC);//V_DC_ADJ_PRC
			cs.setString(8, "");//V_CA_NO
			cs.setString(9, "");//V_CA_SEQ
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_BASE_PRC
			cs.setString(12, "");//V_BEF_LC_LOC_PRC
			cs.setString(13, "");//V_REMARK
			cs.setString(14, V_M_CA_NO);//V_M_CA_NO
			cs.setString(15, V_S_CA_NO);//V_S_CA_NO
			cs.setString(16, "");//V_PARAM3
			cs.setString(17, "");//V_PARAM4
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "CALC");//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_S_TYPE
			cs.setString(5, V_BP_CD);//V_BP_CD
			cs.setString(6, "");//V_BEF_XCH_RATE
			cs.setString(7, "");//V_DC_ADJ_PRC 
			cs.setString(8, "");//V_CA_NO
			cs.setString(9, "");//V_CA_SEQ
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_BASE_PRC
			cs.setString(12, "");//V_BEF_LC_LOC_PRC
			cs.setString(13, "");//V_REMARK
			cs.setString(14, "");//V_PARAM1
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, "");//V_PARAM3
			cs.setString(17, "");//V_PARAM4
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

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
					V_BEF_XCH_RATE = hashMap.get("BEF_XCH_RATE") == null ? "" : hashMap.get("BEF_XCH_RATE").toString();
					V_DC_ADJ_PRC = hashMap.get("DC_ADJ_PRC") == null ? "" : hashMap.get("DC_ADJ_PRC").toString();
					String V_CA_NO = hashMap.get("CA_NO") == null ? "" : hashMap.get("CA_NO").toString();
					String V_CA_SEQ = hashMap.get("CA_SEQ") == null ? "" : hashMap.get("CA_SEQ").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
					String V_BASE_PRC = hashMap.get("BASE_PRC") == null ? "" : hashMap.get("BASE_PRC").toString();
					String V_BEF_LC_LOC_PRC = hashMap.get("BEF_LC_LOC_PRC") == null ? "" : hashMap.get("BEF_LC_LOC_PRC").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_YYYYMM);//V_YYYYMM
					cs.setString(4, V_S_TYPE);//V_S_TYPE
					cs.setString(5, V_BP_CD);//V_BP_CD
					cs.setString(6, V_BEF_XCH_RATE);//V_BEF_XCH_RATE
					cs.setString(7, V_DC_ADJ_PRC);//V_DC_ADJ_PRC
					cs.setString(8, V_CA_NO);//V_CA_NO
					cs.setString(9, V_CA_SEQ);//V_CA_SEQ
					cs.setString(10, V_QTY);//V_QTY
					cs.setString(11, V_BASE_PRC);//V_BASE_PRC
					cs.setString(12, V_BEF_LC_LOC_PRC);//V_BEF_LC_LOC_PRC
					cs.setString(13, V_REMARK);//V_REMARK
					cs.setString(14, "");//V_PARAM1
					cs.setString(15, "");//V_PARAM2
					cs.setString(16, "");//V_PARAM3
					cs.setString(17, "");//V_PARAM4
					cs.setString(18, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BEF_XCH_RATE = jsondata.get("BEF_XCH_RATE") == null ? "" : jsondata.get("BEF_XCH_RATE").toString();
				V_DC_ADJ_PRC = jsondata.get("DC_ADJ_PRC") == null ? "" : jsondata.get("DC_ADJ_PRC").toString();
				String V_CA_NO = jsondata.get("CA_NO") == null ? "" : jsondata.get("CA_NO").toString();
				String V_CA_SEQ = jsondata.get("CA_SEQ") == null ? "" : jsondata.get("CA_SEQ").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				String V_BASE_PRC = jsondata.get("BASE_PRC") == null ? "" : jsondata.get("BASE_PRC").toString();
				String V_BEF_LC_LOC_PRC = jsondata.get("BEF_LC_LOC_PRC") == null ? "" : jsondata.get("BEF_LC_LOC_PRC").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				
				cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_YYYYMM);//V_YYYYMM
				cs.setString(4, V_S_TYPE);//V_S_TYPE
				cs.setString(5, V_BP_CD);//V_BP_CD
				cs.setString(6, V_BEF_XCH_RATE);//V_BEF_XCH_RATE
				cs.setString(7, V_DC_ADJ_PRC);//V_DC_ADJ_PRC 
				cs.setString(8, V_CA_NO);//V_CA_NO
				cs.setString(9, V_CA_SEQ);//V_CA_SEQ
				cs.setString(10, V_QTY);//V_QTY
				cs.setString(11, V_BASE_PRC);//V_BASE_PRC
				cs.setString(12, V_BEF_LC_LOC_PRC);//V_BEF_LC_LOC_PRC
				cs.setString(13, V_REMARK);//V_REMARK
				cs.setString(14, "");//V_PARAM1
				cs.setString(15, "");//V_PARAM2
				cs.setString(16, "");//V_PARAM3
				cs.setString(17, "");//V_PARAM4
				cs.setString(18, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			cs = conn.prepareCall("call USP_003_S_CARBON_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "CALC");//V_TYPE
			cs.setString(3, V_YYYYMM);//V_YYYYMM
			cs.setString(4, "");//V_S_TYPE
			cs.setString(5, V_BP_CD);//V_BP_CD
			cs.setString(6, "");//V_BEF_XCH_RATE
			cs.setString(7, "");//V_DC_ADJ_PRC 
			cs.setString(8, "");//V_CA_NO
			cs.setString(9, "");//V_CA_SEQ
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_BASE_PRC
			cs.setString(12, "");//V_BEF_LC_LOC_PRC
			cs.setString(13, "");//V_REMARK
			cs.setString(14, "");//V_PARAM1
			cs.setString(15, "");//V_PARAM2
			cs.setString(16, "");//V_PARAM3
			cs.setString(17, "");//V_PARAM4
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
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
		if (cs2 != null) try {
			cs2.close();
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


