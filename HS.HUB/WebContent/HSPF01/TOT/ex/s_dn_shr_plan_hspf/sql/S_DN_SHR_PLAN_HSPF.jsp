<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="HSPLATFORM.DbConn"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@page import="org.apache.commons.lang.StringUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "^" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "^" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_ITEM_TYPE_CD = request.getParameter("V_ITEM_TYPE_CD") == null ? "^" : request.getParameter("V_ITEM_TYPE_CD").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_FORW_BP_CD = request.getParameter("V_FORW_BP_CD") == null ? "" : request.getParameter("V_FORW_BP_CD").toUpperCase();
		String V_CONT_TYPE = request.getParameter("V_CONT_TYPE") == null ? "" : request.getParameter("V_CONT_TYPE").toUpperCase();
		String V_WK_HH = request.getParameter("V_WK_HH") == null ? "" : request.getParameter("V_WK_HH").toUpperCase();
		String V_WK_MM = request.getParameter("V_WK_MM") == null ? "" : request.getParameter("V_WK_MM").toUpperCase();
		String V_ENTER_HH = request.getParameter("V_ENTER_HH") == null ? "" : request.getParameter("V_ENTER_HH").toUpperCase();
		String V_ENTER_MM = request.getParameter("V_ENTER_MM") == null ? "" : request.getParameter("V_ENTER_MM").toUpperCase();
		String V_CAR = request.getParameter("V_CAR") == null ? "" : request.getParameter("V_CAR").toUpperCase();
		String V_CAR_USR = request.getParameter("V_CAR_USR") == null ? "" : request.getParameter("V_CAR_USR").toUpperCase();
		String V_CONT_NO = request.getParameter("V_CONT_NO") == null ? "" : request.getParameter("V_CONT_NO").toUpperCase();
		String V_SEAL_NO = request.getParameter("V_SEAL_NO") == null ? "" : request.getParameter("V_SEAL_NO").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_BP_TYPE = request.getParameter("V_BP_TYPE") == null ? "" : request.getParameter("V_BP_TYPE").toUpperCase();
		String V_REQ_NO = request.getParameter("V_REQ_NO") == null ? "" : request.getParameter("V_REQ_NO").toUpperCase();
		String V_CN_NO = request.getParameter("V_CN_NO") == null ? "" : request.getParameter("V_CN_NO").toUpperCase();
		String V_DD_NO = request.getParameter("V_DD_NO") == null ? "" : request.getParameter("V_DD_NO").toUpperCase();
		String V_REQ_DT = (request.getParameter("V_REQ_DT") == null || request.getParameter("V_REQ_DT").equals("null") || request.getParameter("V_REQ_DT").equals("")) ? "" : request.getParameter("V_REQ_DT").toString().substring(0, 10);
		String V_SEL_MM = (request.getParameter("V_SEL_MM") == null || request.getParameter("V_SEL_MM").equals("null") || request.getParameter("V_SEL_MM").equals("")) ? "" : request.getParameter("V_SEL_MM").toString().substring(0, 10);
		String V_W_DD_NO = request.getParameter("V_W_DD_NO") == null ? "" : request.getParameter("V_W_DD_NO").toUpperCase();
		String V_PHONE_NO = request.getParameter("V_PHONE_NO") == null ? "" : request.getParameter("V_PHONE_NO");
		String V_TITLE = request.getParameter("V_TITLE") == null ? "" : request.getParameter("V_TITLE");

		
		//조회
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_S_DN_SHR_PLAN_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_SEL_MM);//V_SEL_MM
			cs.setString(4, "");//V_REQ_NO
			cs.setString(5, "");//V_REQ_DT
			cs.setString(6, "");//V_ITEM_TYPE_CD
			cs.setString(7, "");//V_S_BP_CD
			cs.setString(8, V_FORW_BP_CD);//V_FORW_BP_CD
			cs.setString(9, "");//V_CONT_TYPE
			cs.setString(10, "");//V_WK_HH
			cs.setString(11, "");//V_WK_MM
			cs.setString(12, "");//V_ENTER_HH
			cs.setString(13, "");//V_ENTER_MM
			cs.setString(14, "");//V_CAR
			cs.setString(15, "");//V_CAR_USR
			cs.setString(16, "");//V_CONT_NO
			cs.setString(17, "");//V_SEAL_NO
			cs.setString(18, "");//V_PARAM1
			cs.setString(19, "");//V_PARAM2
			cs.setString(20, "");//V_PARAM3
			cs.setString(21, "");//V_PARAM4
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(23);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("REQ_DT", rs.getString("REQ_DT"));
				subObject.put("REQ_NO", rs.getString("REQ_NO"));
				subObject.put("REQ_USR_NM", rs.getString("REQ_USR_NM"));
				subObject.put("REQ_USR_ID", rs.getString("REQ_USR_ID"));
				subObject.put("ITEM_TYPE_CD", rs.getString("ITEM_TYPE_CD"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("FORW_BP_CD", rs.getString("FORW_BP_CD"));
				subObject.put("CONT_TYPE", rs.getString("CONT_TYPE"));
				subObject.put("WK_HH", rs.getString("WK_HH"));
				subObject.put("WK_MM", rs.getString("WK_MM"));
				subObject.put("STAT_CD", rs.getString("STAT_CD"));
				subObject.put("ENTER_HH", rs.getString("ENTER_HH"));
				subObject.put("ENTER_MM", rs.getString("ENTER_MM"));
				subObject.put("CAR", rs.getString("CAR"));
				subObject.put("CAR_USR", rs.getString("CAR_USR"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
				subObject.put("SEAL_NO", rs.getString("SEAL_NO"));
				subObject.put("S_BP_ALIAS", rs.getString("S_BP_ALIAS"));
				subObject.put("FORW_BP_ALIAS", rs.getString("FORW_BP_ALIAS"));
				subObject.put("DD_NO", rs.getString("DD_NO"));
				subObject.put("HCDG_YN", rs.getString("HCDG_YN"));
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

		} else if (V_TYPE.equals("CN")) {
			String sql = "";
			sql += " SELECT S_BP_CD, FORW_BP_CD, CONT_SIZE, B.BP_NM S_BP_NM ";
			sql += " FROM S_EX_CONT_BOOK_HSPF A ";
			sql += " LEFT OUTER JOIN B_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.S_BP_CD = B.BP_CD ";
			sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
			sql += " AND A.CN_NO = '" + V_CN_NO + "' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("FORW_BP_CD", rs.getString("FORW_BP_CD"));
				subObject.put("CONT_SIZE", rs.getString("CONT_SIZE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("REQ")) {
			String V_RESULT_REQ_NO = "";
			
			cs = conn.prepareCall("call USP_S_DN_SHR_PLAN_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_SEL_MM);//V_SEL_MM
			cs.setString(4, V_REQ_NO);//V_REQ_NO
			cs.setString(5, V_REQ_DT);//V_REQ_DT
			cs.setString(6, V_ITEM_TYPE_CD);//V_ITEM_TYPE_CD
			cs.setString(7, V_S_BP_CD);//V_S_BP_CD
			cs.setString(8, V_FORW_BP_CD);//V_FORW_BP_CD
			cs.setString(9, V_CONT_TYPE);//V_CONT_TYPE
			cs.setString(10, V_WK_HH);//V_WK_HH
			cs.setString(11, V_WK_MM);//V_WK_MM
			cs.setString(12, V_ENTER_HH);//V_ENTER_HH
			cs.setString(13, V_ENTER_MM);//V_ENTER_MM
			cs.setString(14, V_CAR);//V_CAR
			cs.setString(15, V_CAR_USR);//V_CAR_USR
			cs.setString(16, V_CONT_NO);//V_CONT_NO
			cs.setString(17, V_SEAL_NO);//V_SEAL_NO
			cs.setString(18, V_CN_NO);//V_CN_NO
			cs.setString(19, "");//V_PARAM2
			cs.setString(20, "");//V_PARAM3
			cs.setString(21, "");//V_PARAM4
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(23);

			while (rs.next()) {
				V_RESULT_REQ_NO = rs.getString("REQ_NO");
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", V_RESULT_REQ_NO);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

			//아이템수정
		} else if (V_TYPE.equals("CFM") || V_TYPE.equals("U") || V_TYPE.equals("U2") || V_TYPE.equals("D") || V_TYPE.equals("CFM_N") || V_TYPE.equals("W_SAVE")) {
			cs = conn.prepareCall("call USP_S_DN_SHR_PLAN_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_SEL_MM);//V_SEL_MM
			cs.setString(4, V_REQ_NO);//V_REQ_NO
			cs.setString(5, V_REQ_DT);//V_REQ_DT
			cs.setString(6, V_ITEM_TYPE_CD);//V_ITEM_TYPE_CD
			cs.setString(7, V_S_BP_CD);//V_S_BP_CD
			cs.setString(8, V_FORW_BP_CD);//V_FORW_BP_CD
			cs.setString(9, V_CONT_TYPE);//V_CONT_TYPE
			cs.setString(10, V_WK_HH);//V_WK_HH
			cs.setString(11, V_WK_MM);//V_WK_MM
			cs.setString(12, V_ENTER_HH);//V_ENTER_HH
			cs.setString(13, V_ENTER_MM);//V_ENTER_MM
			cs.setString(14, V_CAR);//V_CAR
			cs.setString(15, V_CAR_USR);//V_CAR_USR
			cs.setString(16, V_CONT_NO);//V_CONT_NO
			cs.setString(17, V_SEAL_NO);//V_SEAL_NO
			cs.setString(18, "");//V_PARAM1
			cs.setString(19, "");//V_PARAM2
			cs.setString(20, "");//V_PARAM3
			cs.setString(21, "");//V_PARAM4
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			jsonObject.put("success", true);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

			//아이템수정
		} else if (V_TYPE.equals("CNTR")) {
			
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
			
			/* subObject = new JSONObject();
			subObject.put("BP_CD", "N");
			subObject.put("BP_ALIAS", "없음");
			subObject.put("EMAIL", "");
			subObject.put("EMAIL_CC", "");
			jsonArray.add(subObject); */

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

		}
		else if (V_TYPE.equals("S_Pack")) {
		
			cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_W_DD_NO);// DD_NO
			cs.setString(4, "");// DD_SEQ
			cs.setString(5, "");// ITEM_CD
			cs.setString(6, "");// DD_QTY
			cs.setString(7, "");// CONT_NO
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(9);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("DD_NO", rs.getString("DD_NO"));
				subObject.put("DD_SEQ", rs.getString("DD_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("DD_QTY", rs.getString("DD_QTY"));
				subObject.put("PALLET_QTY", rs.getString("PALLET_QTY"));
				subObject.put("CONT_QTY", rs.getString("CONT_QTY"));
				subObject.put("DIFF_QTY", rs.getString("DIFF_QTY"));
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
		
		else if (V_TYPE.equals("S_Cont")) {
			cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_W_DD_NO);// DD_NO
			cs.setString(4, "");// DD_SEQ
			cs.setString(5, "");// ITEM_CD
			cs.setString(6, "");// DD_QTY
			cs.setString(7, "");// CONT_NO
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("DD_NO", rs.getString("DD_NO"));
				subObject.put("DD_SEQ", rs.getString("DD_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("DD_QTY", rs.getString("DD_QTY"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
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
		} 
		
		else if(V_TYPE.equals("S_Count")){
			V_CONT_NO = V_CONT_NO.toLowerCase();
			DbConn dbcon = new DbConn();
			String sql = "";
			String strField = "";

				sql = " SELECT COUNT(*) AS CNT ";
				sql += " FROM S_DN_SHR_PACKING_PLAN_HSPF ";
				sql += " WHERE DD_NO = '" + V_W_DD_NO + "' ";
				sql += "  AND CONT_NO = '" + V_CONT_NO + "' ";

				strField = "CNT"; //리턴필드 정의		

			String debug_yn = "N";
			jsonArray = dbcon.select(sql, strField, debug_yn);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		}
		
		else if (V_TYPE.equals("Sync_Pack")) {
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
					V_W_DD_NO = hashMap.get("DD_NO") == null ? "" : hashMap.get("DD_NO").toString().toUpperCase();
					String V_DD_SEQ = hashMap.get("DD_SEQ") == null ? "" : hashMap.get("DD_SEQ").toString().toUpperCase();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_DD_QTY = hashMap.get("DD_QTY") == null ? "" : hashMap.get("DD_QTY").toString();
					V_CONT_NO = hashMap.get("CONT_NO") == null ? "" : hashMap.get("CONT_NO").toString();

					cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, V_W_DD_NO);//V_W_DD_NO			
					cs.setString(4, V_DD_SEQ);//V_DD_SEQ			
					cs.setString(5, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(6, V_DD_QTY);//V_DD_QTY			
					cs.setString(7, V_CONT_NO);//V_CONT_NO			
					cs.setString(8, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_W_DD_NO = jsondata.get("DD_NO") == null ? "" : jsondata.get("DD_NO").toString().toUpperCase();
				String V_DD_SEQ = jsondata.get("DD_SEQ") == null ? "" : jsondata.get("DD_SEQ").toString().toUpperCase();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_DD_QTY = jsondata.get("DD_QTY") == null ? "" : jsondata.get("DD_QTY").toString();
				V_CONT_NO = jsondata.get("CONT_NO") == null ? "" : jsondata.get("CONT_NO").toString();
			
				cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, V_W_DD_NO);//V_W_DD_NO			
				cs.setString(4, V_DD_SEQ);//V_DD_SEQ			
				cs.setString(5, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(6, V_DD_QTY);//V_DD_QTY			
				cs.setString(7, V_CONT_NO);//V_CONT_NO			
				cs.setString(8, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
		}
		
		else if (V_TYPE.equals("D_Pack")) {

			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < 1; i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_W_DD_NO = hashMap.get("DD_NO") == null ? "" : hashMap.get("DD_NO").toString().toUpperCase();
					V_CONT_NO = V_CONT_NO.toLowerCase();
					cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, V_W_DD_NO);//V_W_DD_NO			
					cs.setString(4, "");//V_DD_SEQ			
					cs.setString(5, "");//V_ITEM_CD			
					cs.setString(6, "");//V_DD_QTY			
					cs.setString(7, V_CONT_NO);//V_CONT_NO			
					cs.setString(8, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_W_DD_NO = jsondata.get("DD_NO") == null ? "" : jsondata.get("DD_NO").toString().toUpperCase();
				V_CONT_NO = V_CONT_NO.toLowerCase();
				cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, V_W_DD_NO);//V_W_DD_NO			
				cs.setString(4, "");//V_DD_SEQ			
				cs.setString(5, "");//V_ITEM_CD			
				cs.setString(6, "");//V_DD_QTY			
				cs.setString(7, V_CONT_NO);//V_CONT_NO			
				cs.setString(8, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
		}
			
		else if (V_TYPE.equals("Sync_Sms")) {		
			cs = conn.prepareCall("call USP_S_DN_DIREC_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_PHONE_NO);//V_W_DD_NO			
			cs.setString(4, "");//V_DD_SEQ			
			cs.setString(5, "");//V_ITEM_CD			
			cs.setString(6, "");//V_DD_QTY			
			cs.setString(7, V_TITLE);//V_CONT_NO			
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
	
		}
					
		/* else if (V_TYPE.equals("SYNC")) {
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
					V_GROUP_TYPE_CD = hashMap.get("GROUP_TYPE_CD") == null ? "" : hashMap.get("GROUP_TYPE_CD").toString();
					V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String V_PLAN_NO = hashMap.get("PLAN_NO") == null ? "" : hashMap.get("PLAN_NO").toString();
					String V_CGP_NM = hashMap.get("CGP_NM") == null ? "" : hashMap.get("CGP_NM").toString();
					String V_FROM_DT = hashMap.get("FROM_DT") == null ? "" : hashMap.get("FROM_DT").toString().substring(0, 10);
					String V_TO_DT = hashMap.get("TO_DT") == null ? "" : hashMap.get("TO_DT").toString().substring(0, 10);

					cs = conn.prepareCall("call USP_S_DN_SHR_PLAN_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, "");//V_S_TYPE
					cs.setString(4, "");//V_YYYYMM
					cs.setString(5, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
					cs.setString(6, V_M_BP_CD);//V_M_BP_CD
					cs.setString(7, "");//V_M_BP_NM
					cs.setString(8, V_CGP_NM);//V_CGP_NM
					cs.setString(9, V_FROM_DT);//V_FROM_DT
					cs.setString(10, V_TO_DT);//V_TO_DT
					cs.setString(11, V_PLAN_NO);//V_PLAN_NO
					cs.setString(12, "");//V_PARAM1
					cs.setString(13, "");//V_PARAM2
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_GROUP_TYPE_CD = jsondata.get("GROUP_TYPE_CD") == null ? "" : jsondata.get("GROUP_TYPE_CD").toString();
				V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String V_PLAN_NO = jsondata.get("PLAN_NO") == null ? "" : jsondata.get("PLAN_NO").toString();
				String V_CGP_NM = jsondata.get("CGP_NM") == null ? "" : jsondata.get("CGP_NM").toString();
				String V_FROM_DT = jsondata.get("FROM_DT") == null ? "" : jsondata.get("FROM_DT").toString().substring(0, 10);
				String V_TO_DT = jsondata.get("TO_DT") == null ? "" : jsondata.get("TO_DT").toString().substring(0, 10);

				cs = conn.prepareCall("call USP_S_DN_SHR_PLAN_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, "");//V_S_TYPE
				cs.setString(4, "");//V_YYYYMM
				cs.setString(5, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
				cs.setString(6, V_M_BP_CD);//V_M_BP_CD
				cs.setString(7, "");//V_M_BP_NM
				cs.setString(8, V_CGP_NM);//V_CGP_NM
				cs.setString(9, V_FROM_DT);//V_FROM_DT
				cs.setString(10, V_TO_DT);//V_TO_DT
				cs.setString(11, V_PLAN_NO);//V_PLAN_NO
				cs.setString(12, "");//V_PARAM1
				cs.setString(13, "");//V_PARAM2
				cs.setString(14, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
		} */

	} catch (Exception e) {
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



