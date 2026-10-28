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

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_ETD_FR = request.getParameter("V_ETD_FR") == null ? "" : request.getParameter("V_ETD_FR").substring(0, 10);
		String V_ETD_TO = request.getParameter("V_ETD_TO") == null ? "" : request.getParameter("V_ETD_TO").substring(0, 10);
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_BP_TYPE = request.getParameter("V_BP_TYPE") == null ? "" : request.getParameter("V_BP_TYPE").toUpperCase();
		String V_FORW_BP_CD = request.getParameter("V_FORW_BP_CD") == null ? "" : request.getParameter("V_FORW_BP_CD").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_S_EX_CONT_BOOK_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_CN_NO
			cs.setString(4, V_S_BP_CD);//V_S_BP_CD
			cs.setString(5, V_S_BP_NM);//V_S_BP_NM
			cs.setString(6, V_ETD_FR);//V_ETD_FR
			cs.setString(7, V_ETD_TO);//V_ETD_TO
			cs.setString(8, V_FORW_BP_CD);//V_FORW_BP_CD
			cs.setString(9, "");//V_LOADING_PORT
			cs.setString(10, "");//V_DISCHGE_PORT
			cs.setString(11, "");//V_CONT_SIZE
			cs.setString(12, "");//V_CONT_QTY
			cs.setString(13, "");//V_WORK_AREA
			cs.setString(14, "");//V_OFFER_CD
			cs.setString(15, "");//V_OFFER_NM
			cs.setString(16, "");//V_DOC_END_DT
			cs.setString(17, "");//V_CARGO_END_DT
			cs.setString(18, "");//V_ETD
			cs.setString(19, "");//V_ETA
			cs.setString(20, "");//V_PARAM1
			cs.setString(21, "");//V_PARAM2
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);

			cs.executeQuery();

			rs = (ResultSet) cs.getObject(23);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CN_NO", rs.getString("CN_NO"));
				subObject.put("FORW_BP_CD", rs.getString("FORW_BP_CD"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("DISCHGE_PORT", rs.getString("DISCHGE_PORT"));
				subObject.put("CONT_SIZE", rs.getString("CONT_SIZE"));
				subObject.put("CONT_QTY", rs.getString("CONT_QTY"));
				subObject.put("WORK_AREA", rs.getString("WORK_AREA"));
				subObject.put("OFFER_CD", rs.getString("OFFER_CD"));
				subObject.put("OFFER_NM", rs.getString("OFFER_NM"));
				subObject.put("DOC_END_DT", rs.getString("DOC_END_DT"));
				subObject.put("CARGO_END_DT", rs.getString("CARGO_END_DT"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("ETA", rs.getString("ETA"));
				subObject.put("CFM_FINAL", rs.getString("CFM_FINAL"));
				subObject.put("CFM_FORW", rs.getString("CFM_FORW"));
				subObject.put("REQ_NO", rs.getString("REQ_NO"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CFM_FINAL")) {
			String V_CN_NO = request.getParameter("V_CN_NO") == null ? "" : request.getParameter("V_CN_NO").toUpperCase();

			cs = conn.prepareCall("call USP_S_EX_CONT_BOOK_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_CN_NO);//V_CN_NO
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, "");//V_S_BP_NM
			cs.setString(6, "");//V_ETD_FR
			cs.setString(7, "");//V_ETD_TO
			cs.setString(8, "");//V_FORW_BP_CD
			cs.setString(9, "");//V_LOADING_PORT
			cs.setString(10, "");//V_DISCHGE_PORT
			cs.setString(11, "");//V_CONT_SIZE
			cs.setString(12, "");//V_CONT_QTY
			cs.setString(13, "");//V_WORK_AREA
			cs.setString(14, "");//V_OFFER_CD
			cs.setString(15, "");//V_OFFER_NM
			cs.setString(16, "");//V_DOC_END_DT
			cs.setString(17, "");//V_CARGO_END_DT
			cs.setString(18, "");//V_ETD
			cs.setString(19, "");//V_ETA
			cs.setString(20, "");//V_PARAM1
			cs.setString(21, "");//V_PARAM2
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);

			cs.executeQuery();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CFM_FORW")) {
			String V_CN_NO = request.getParameter("V_CN_NO") == null ? "" : request.getParameter("V_CN_NO").toUpperCase();

			cs = conn.prepareCall("call USP_S_EX_CONT_BOOK_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_CN_NO);//V_CN_NO
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, "");//V_S_BP_NM
			cs.setString(6, "");//V_ETD_FR
			cs.setString(7, "");//V_ETD_TO
			cs.setString(8, "");//V_FORW_BP_CD
			cs.setString(9, "");//V_LOADING_PORT
			cs.setString(10, "");//V_DISCHGE_PORT
			cs.setString(11, "");//V_CONT_SIZE
			cs.setString(12, "");//V_CONT_QTY
			cs.setString(13, "");//V_WORK_AREA
			cs.setString(14, "");//V_OFFER_CD
			cs.setString(15, "");//V_OFFER_NM
			cs.setString(16, "");//V_DOC_END_DT
			cs.setString(17, "");//V_CARGO_END_DT
			cs.setString(18, "");//V_ETD
			cs.setString(19, "");//V_ETA
			cs.setString(20, "");//V_PARAM1
			cs.setString(21, "");//V_PARAM2
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);

			cs.executeQuery();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CNTR")) {

			String sql = "";
			sql += " SELECT BP_ALIAS, BP_CD, EMAIL, EMAIL_CC ";
			sql += " FROM S_INV_BIZ_HSPF ";
			sql += " WHERE BP_TYPE LIKE '%" + V_BP_TYPE + "%' AND COMP_ID = '" + V_COMP_ID + "' ";

			rs = stmt.executeQuery(sql);

			subObject = new JSONObject();
			subObject.put("BP_CD", "T");
			subObject.put("BP_ALIAS", "전체");
			subObject.put("EMAIL", "");
			subObject.put("EMAIL_CC", "");
			jsonArray.add(subObject);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_ALIAS", rs.getString("BP_ALIAS"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				subObject.put("EMAIL_CC", rs.getString("EMAIL_CC"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CNTR2")) {

			String sql = "";
			sql += " SELECT BP_ALIAS, BP_CD, EMAIL, EMAIL_CC ";
			sql += " FROM S_INV_BIZ_HSPF ";
			sql += " WHERE BP_TYPE LIKE '%" + V_BP_TYPE + "%' AND COMP_ID = '" + V_COMP_ID + "' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_ALIAS", rs.getString("BP_ALIAS"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				subObject.put("EMAIL_CC", rs.getString("EMAIL_CC"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("TYPE")) {
			String sql = "";
			sql += " SELECT CASE WHEN C.BP_CD IS NOT NULL THEN 'D' ELSE NVL(B.BP_TYPE,'E') END BP_TYPE ";
			sql += " FROM Z_USR_INFO_HSPF A ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.BP_CD = B.BP_CD ";
			sql += " LEFT OUTER JOIN M_IMP_CHK_CORP_TOT_HSPF C ";
			sql += " ON A.COMP_ID = C.COMP_ID ";
			sql += " AND A.BP_CD = C.BP_CD ";
			sql += " AND C.OVERSEA_YN = 'Y' ";
			sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
			sql += " AND A.USR_ID = '" + V_USR_ID + "' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_TYPE", rs.getString("BP_TYPE"));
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
			String result_cn_no = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString().toUpperCase();
					String V_CN_NO = hashMap.get("CN_NO") == null ? "" : hashMap.get("CN_NO").toString().toUpperCase();
					V_FORW_BP_CD = hashMap.get("FORW_BP_CD") == null ? "" : hashMap.get("FORW_BP_CD").toString().toUpperCase();
					String V_LOADING_PORT = hashMap.get("LOADING_PORT") == null ? "" : hashMap.get("LOADING_PORT").toString().toUpperCase();
					String V_DISCHGE_PORT = hashMap.get("DISCHGE_PORT") == null ? "" : hashMap.get("DISCHGE_PORT").toString().toUpperCase();
					String V_CONT_SIZE = hashMap.get("CONT_SIZE") == null ? "" : hashMap.get("CONT_SIZE").toString().toUpperCase();
					String V_CONT_QTY = hashMap.get("CONT_QTY") == null ? "" : hashMap.get("CONT_QTY").toString().toUpperCase();
					String V_WORK_AREA = hashMap.get("WORK_AREA") == null ? "" : hashMap.get("WORK_AREA").toString().toUpperCase();
					String V_OFFER_CD = hashMap.get("OFFER_CD") == null ? "" : hashMap.get("OFFER_CD").toString().toUpperCase();
					String V_OFFER_NM = hashMap.get("OFFER_NM") == null ? "" : hashMap.get("OFFER_NM").toString().toUpperCase();
					String V_ETD = hashMap.get("ETD") == null ? "" : hashMap.get("ETD").toString().toUpperCase().substring(0, 10);
					String V_ETA = hashMap.get("ETA") == null ? "" : hashMap.get("ETA").toString().toUpperCase().substring(0, 10);
					String V_DOC_END_DT = hashMap.get("DOC_END_DT") == null ? "" : hashMap.get("DOC_END_DT").toString().toUpperCase().substring(0, 10);
					String V_CARGO_END_DT = hashMap.get("CARGO_END_DT") == null ? "" : hashMap.get("CARGO_END_DT").toString().toUpperCase().substring(0, 10);

					cs = conn.prepareCall("call USP_S_EX_CONT_BOOK_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_CN_NO);//V_CN_NO
					cs.setString(4, V_S_BP_CD);//V_S_BP_CD
					cs.setString(5, "");//V_S_BP_NM
					cs.setString(6, "");//V_ETD_FR
					cs.setString(7, "");//V_ETD_TO
					cs.setString(8, V_FORW_BP_CD);//V_FORW_BP_CD
					cs.setString(9, V_LOADING_PORT);//V_LOADING_PORT
					cs.setString(10, V_DISCHGE_PORT);//V_DISCHGE_PORT
					cs.setString(11, V_CONT_SIZE);//V_CONT_SIZE
					cs.setString(12, V_CONT_QTY);//V_CONT_QTY
					cs.setString(13, V_WORK_AREA);//V_WORK_AREA
					cs.setString(14, V_OFFER_CD);//V_OFFER_CD
					cs.setString(15, V_OFFER_NM);//V_OFFER_NM
					cs.setString(16, V_DOC_END_DT);//V_DOC_END_DT
					cs.setString(17, V_CARGO_END_DT);//V_CARGO_END_DT
					cs.setString(18, V_ETD);//V_ETD
					cs.setString(19, V_ETA);//V_ETA
					cs.setString(20, "");//V_PARAM1
					cs.setString(21, "");//V_PARAM2
					cs.setString(22, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);

					cs.executeQuery();

					rs = (ResultSet) cs.getObject(23);
					while (rs.next()) {
						if (!rs.getString("CN_NO").equals("NO")) {
							result_cn_no += rs.getString("CN_NO") + ",";
						}
					}
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString().toUpperCase();
				String V_CN_NO = jsondata.get("CN_NO") == null ? "" : jsondata.get("CN_NO").toString().toUpperCase();
				V_FORW_BP_CD = jsondata.get("FORW_BP_CD") == null ? "" : jsondata.get("FORW_BP_CD").toString().toUpperCase();
				String V_LOADING_PORT = jsondata.get("LOADING_PORT") == null ? "" : jsondata.get("LOADING_PORT").toString().toUpperCase();
				String V_DISCHGE_PORT = jsondata.get("DISCHGE_PORT") == null ? "" : jsondata.get("DISCHGE_PORT").toString().toUpperCase();
				String V_CONT_SIZE = jsondata.get("CONT_SIZE") == null ? "" : jsondata.get("CONT_SIZE").toString().toUpperCase();
				String V_CONT_QTY = jsondata.get("CONT_QTY") == null ? "" : jsondata.get("CONT_QTY").toString().toUpperCase();
				String V_WORK_AREA = jsondata.get("WORK_AREA") == null ? "" : jsondata.get("WORK_AREA").toString().toUpperCase();
				String V_OFFER_CD = jsondata.get("OFFER_CD") == null ? "" : jsondata.get("OFFER_CD").toString().toUpperCase();
				String V_OFFER_NM = jsondata.get("OFFER_NM") == null ? "" : jsondata.get("OFFER_NM").toString().toUpperCase();
				String V_ETD = jsondata.get("ETD") == null ? "" : jsondata.get("ETD").toString().toUpperCase().substring(0, 10);
				String V_ETA = jsondata.get("ETA") == null ? "" : jsondata.get("ETA").toString().toUpperCase().substring(0, 10);
				String V_DOC_END_DT = jsondata.get("DOC_END_DT") == null ? "" : jsondata.get("DOC_END_DT").toString().toUpperCase().substring(0, 10);
				String V_CARGO_END_DT = jsondata.get("CARGO_END_DT") == null ? "" : jsondata.get("CARGO_END_DT").toString().toUpperCase().substring(0, 10);

				cs = conn.prepareCall("call USP_S_EX_CONT_BOOK_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CN_NO);//V_CN_NO
				cs.setString(4, V_S_BP_CD);//V_S_BP_CD
				cs.setString(5, "");//V_S_BP_NM
				cs.setString(6, "");//V_ETD_FR
				cs.setString(7, "");//V_ETD_TO
				cs.setString(8, V_FORW_BP_CD);//V_FORW_BP_CD
				cs.setString(9, V_LOADING_PORT);//V_LOADING_PORT
				cs.setString(10, V_DISCHGE_PORT);//V_DISCHGE_PORT
				cs.setString(11, V_CONT_SIZE);//V_CONT_SIZE
				cs.setString(12, V_CONT_QTY);//V_CONT_QTY
				cs.setString(13, V_WORK_AREA);//V_WORK_AREA
				cs.setString(14, V_OFFER_CD);//V_OFFER_CD
				cs.setString(15, V_OFFER_NM);//V_OFFER_NM
				cs.setString(16, V_DOC_END_DT);//V_DOC_END_DT
				cs.setString(17, V_CARGO_END_DT);//V_CARGO_END_DT
				cs.setString(18, V_ETD);//V_ETD
				cs.setString(19, V_ETA);//V_ETA
				cs.setString(20, "");//V_PARAM1
				cs.setString(21, "");//V_PARAM2
				cs.setString(22, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);

				cs.executeQuery();

				rs = (ResultSet) cs.getObject(23);
				while (rs.next()) {
					if (!rs.getString("CN_NO").equals("NO")) {
						result_cn_no += rs.getString("CN_NO") + ",";
					}
				}
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(result_cn_no);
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


