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
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_LOADING_DT_FR = request.getParameter("V_LOADING_DT_FR") == null ? "" : request.getParameter("V_LOADING_DT_FR").toString().substring(0, 10);
		String V_LOADING_DT_TO = request.getParameter("V_LOADING_DT_TO") == null ? "" : request.getParameter("V_LOADING_DT_TO").toString().substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toString().toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toString().toUpperCase();
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();
		String V_GMTS_BP_CD = request.getParameter("V_GMTS_BP_CD") == null ? "" : request.getParameter("V_GMTS_BP_CD").toUpperCase();
		String V_FORW_BP_CD = request.getParameter("V_FORW_BP_CD") == null ? "" : request.getParameter("V_FORW_BP_CD").toUpperCase();
		String V_GR_REQ_DT = request.getParameter("V_GR_REQ_DT") == null || request.getParameter("V_GR_REQ_DT").equals("") || request.getParameter("V_GR_REQ_DT").equals("null") ? "" : request.getParameter("V_GR_REQ_DT").toString().substring(0, 10);
		String V_CC_REQ_DT = request.getParameter("V_CC_REQ_DT") == null || request.getParameter("V_CC_REQ_DT").equals("") || request.getParameter("V_CC_REQ_DT").equals("null") ? "" : request.getParameter("V_CC_REQ_DT").toString().substring(0, 10);

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_CC_REQ_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");

			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_LOADING_DT_FR);//V_LOADING_DT_FR
			cs.setString(4, V_LOADING_DT_TO);//V_LOADING_DT_TO
			cs.setString(5, V_ITEM_CD);//V_ITEM_CD
			cs.setString(6, V_ITEM_NM);//V_ITEM_NM
			cs.setString(7, V_M_BP_NM);//V_M_BP_NM
			cs.setString(8, V_BL_DOC_NO);//V_BL_DOC_NO
			cs.setString(9, "");//V_BL_NO
			cs.setString(10, "");//V_BL_SEQ
			cs.setString(11, "");//V_QTY
			cs.setString(12, "");//V_FORW_BP_CD
			cs.setString(13, "");//V_GMTS_BP_CD
			cs.setString(14, "");//V_CC_REQ_DT
			cs.setString(15, "");//V_GR_REQ_DT
			cs.setString(16, "");//V_TMP1
			cs.setString(17, "");//V_TMP2
			cs.setString(18, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(19);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("BL_SEQ", rs.getString("BL_SEQ"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("SPEC", rs.getString("SPEC"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("TOTAL_QTY", rs.getString("TOTAL_QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IN_TERMS_NM", rs.getString("IN_TERMS_NM"));
				subObject.put("PAY_METH_NM", rs.getString("PAY_METH_NM"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("CC_REMAIN_QTY", rs.getString("CC_REMAIN_QTY"));
				subObject.put("CC_RM_BOX_QTY", rs.getString("CC_RM_BOX_QTY"));
				subObject.put("ED_NO", rs.getString("ED_NO"));
				subObject.put("ID_DT", rs.getString("ID_DT"));
				subObject.put("CC_DT", rs.getString("CC_DT"));
				subObject.put("GR_DT", rs.getString("GR_DT"));
				subObject.put("CC_REQ_DT", rs.getString("CC_REQ_DT"));
				subObject.put("GR_REQ_DT", rs.getString("GR_REQ_DT"));
				subObject.put("FORW_BP_NM", rs.getString("FORW_BP_NM"));
				subObject.put("GMTS_BP_NM", rs.getString("GMTS_BP_NM"));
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
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_BL_NO = hashMap.get("BL_NO") == null ? "" : hashMap.get("BL_NO").toString();
					String V_BL_SEQ = hashMap.get("BL_SEQ") == null ? "" : hashMap.get("BL_SEQ").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();

					cs = conn.prepareCall("call USP_003_M_CC_REQ_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");

					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_LOADING_DT_FR);//V_LOADING_DT_FR
					cs.setString(4, V_LOADING_DT_TO);//V_LOADING_DT_TO
					cs.setString(5, V_ITEM_CD);//V_ITEM_CD
					cs.setString(6, V_ITEM_NM);//V_ITEM_NM
					cs.setString(7, V_M_BP_NM);//V_M_BP_NM
					cs.setString(8, V_BL_DOC_NO);//V_BL_DOC_NO
					cs.setString(9, V_BL_NO);//V_BL_NO
					cs.setString(10, V_BL_SEQ);//V_BL_SEQ
					cs.setString(11, V_QTY);//V_QTY
					cs.setString(12, V_FORW_BP_CD);//V_FORW_BP_CD
					cs.setString(13, V_GMTS_BP_CD);//V_GMTS_BP_CD
					cs.setString(14, V_CC_REQ_DT);//V_CC_REQ_DT
					cs.setString(15, V_GR_REQ_DT);//V_GR_REQ_DT
					cs.setString(16, "");//V_TMP1
					cs.setString(17, "");//V_TMP2
					cs.setString(18, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_BL_NO = jsondata.get("BL_NO") == null ? "" : jsondata.get("BL_NO").toString();
				String V_BL_SEQ = jsondata.get("BL_SEQ") == null ? "" : jsondata.get("BL_SEQ").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				
				cs = conn.prepareCall("call USP_003_M_CC_REQ_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");

				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_LOADING_DT_FR);//V_LOADING_DT_FR
				cs.setString(4, V_LOADING_DT_TO);//V_LOADING_DT_TO
				cs.setString(5, V_ITEM_CD);//V_ITEM_CD
				cs.setString(6, V_ITEM_NM);//V_ITEM_NM
				cs.setString(7, V_M_BP_NM);//V_M_BP_NM
				cs.setString(8, V_BL_DOC_NO);//V_BL_DOC_NO
				cs.setString(9, V_BL_NO);//V_BL_NO
				cs.setString(10, V_BL_SEQ);//V_BL_SEQ
				cs.setString(11, V_QTY);//V_QTY
				cs.setString(12, V_FORW_BP_CD);//V_FORW_BP_CD
				cs.setString(13, V_GMTS_BP_CD);//V_GMTS_BP_CD
				cs.setString(14, V_CC_REQ_DT);//V_CC_REQ_DT
				cs.setString(15, V_GR_REQ_DT);//V_GR_REQ_DT
				cs.setString(16, "");//V_TMP1
				cs.setString(17, "");//V_TMP2
				cs.setString(18, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(19, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			// 				System.out.println(jsonObject);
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


