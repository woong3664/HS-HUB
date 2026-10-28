<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@ include file="/HSPF01/common/DB_Connection_HSDW.jsp"%>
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
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "^" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		//조회
		if (V_TYPE.equals("S")) {
			cs = dw_conn.prepareCall("call USP_B_OCR_DOC_H_HSPF(?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_ITEM_NM);//V_ITEM_NM
			cs.registerOutParameter(3, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(3);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("DOC_TYPE_NM", rs.getString("DOC_TYPE_NM"));
				subObject.put("DOC_DIV_TYPE1", rs.getString("DOC_DIV_TYPE1"));
				subObject.put("X_ST_VAL1", rs.getString("X_ST_VAL1"));
				subObject.put("X_ED_VAL1", rs.getString("X_ED_VAL1"));
				subObject.put("Y_ST_VAL1", rs.getString("Y_ST_VAL1"));
				subObject.put("Y_ED_VAL1", rs.getString("Y_ED_VAL1"));
				subObject.put("DOC_DIV_TYPE2", rs.getString("DOC_DIV_TYPE2"));
				subObject.put("X_ST_VAL2", rs.getString("X_ST_VAL2"));
				subObject.put("X_ED_VAL2", rs.getString("X_ED_VAL2"));
				subObject.put("Y_ST_VAL2", rs.getString("Y_ST_VAL2"));
				subObject.put("Y_ED_VAL2", rs.getString("Y_ED_VAL2"));
				subObject.put("DOC_DIV_TYPE3", rs.getString("DOC_DIV_TYPE3"));
				subObject.put("X_ST_VAL3", rs.getString("X_ST_VAL3"));
				subObject.put("X_ED_VAL3", rs.getString("X_ED_VAL3"));
				subObject.put("Y_ST_VAL3", rs.getString("Y_ST_VAL3"));
				subObject.put("Y_ED_VAL3", rs.getString("Y_ED_VAL3"));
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
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String DOC_TYPE = hashMap.get("DOC_TYPE") == null ? "" : hashMap.get("DOC_TYPE").toString();
					String DOC_TYPE_NM = hashMap.get("DOC_TYPE_NM") == null ? "" : hashMap.get("DOC_TYPE_NM").toString();
					String DOC_DIV_TYPE1 = hashMap.get("DOC_DIV_TYPE1") == null ? "" : hashMap.get("DOC_DIV_TYPE1").toString();
					String X_ST_VAL1 = hashMap.get("X_ST_VAL1") == null ? "" : hashMap.get("X_ST_VAL1").toString();
					String X_ED_VAL1 = hashMap.get("X_ED_VAL1") == null ? "" : hashMap.get("X_ED_VAL1").toString();
					String Y_ST_VAL1 = hashMap.get("Y_ST_VAL1") == null ? "" : hashMap.get("Y_ST_VAL1").toString();
					String Y_ED_VAL1 = hashMap.get("Y_ED_VAL1") == null ? "" : hashMap.get("Y_ED_VAL1").toString();
					String DOC_DIV_TYPE2 = hashMap.get("DOC_DIV_TYPE2") == null ? "" : hashMap.get("DOC_DIV_TYPE2").toString();
					String X_ST_VAL2 = hashMap.get("X_ST_VAL2") == null ? "" : hashMap.get("X_ST_VAL2").toString();
					String X_ED_VAL2 = hashMap.get("X_ED_VAL2") == null ? "" : hashMap.get("X_ED_VAL2").toString();
					String Y_ST_VAL2 = hashMap.get("Y_ST_VAL2") == null ? "" : hashMap.get("Y_ST_VAL2").toString();
					String Y_ED_VAL2 = hashMap.get("Y_ED_VAL2") == null ? "" : hashMap.get("Y_ED_VAL2").toString();
					String DOC_DIV_TYPE3 = hashMap.get("DOC_DIV_TYPE3") == null ? "" : hashMap.get("DOC_DIV_TYPE3").toString();
					String X_ST_VAL3 = hashMap.get("X_ST_VAL3") == null ? "" : hashMap.get("X_ST_VAL3").toString();
					String X_ED_VAL3 = hashMap.get("X_ED_VAL3") == null ? "" : hashMap.get("X_ED_VAL3").toString();
					String Y_ST_VAL3 = hashMap.get("Y_ST_VAL3") == null ? "" : hashMap.get("Y_ST_VAL3").toString();
					String Y_ED_VAL3 = hashMap.get("Y_ED_VAL3") == null ? "" : hashMap.get("Y_ED_VAL3").toString();


					cs = dw_conn.prepareCall("call USP_B_OCR_DOC_H_HSPF_MGM(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, DOC_TYPE);//
					cs.setString(3, DOC_TYPE_NM);//
					cs.setString(4, DOC_DIV_TYPE1);//
					cs.setString(5, X_ST_VAL1);//
					cs.setString(6, X_ED_VAL1);//
					cs.setString(7, Y_ST_VAL1);//
					cs.setString(8, Y_ED_VAL1);//
					cs.setString(9, DOC_DIV_TYPE2);//
					cs.setString(10, X_ST_VAL2);//
					cs.setString(11, X_ED_VAL2);//
					cs.setString(12, Y_ST_VAL2);//
					cs.setString(13, Y_ED_VAL2);//
					cs.setString(14, DOC_DIV_TYPE3);//
					cs.setString(15, X_ST_VAL3);//
					cs.setString(16, X_ED_VAL3);//
					cs.setString(17, Y_ST_VAL3);//
					cs.setString(18, Y_ED_VAL3);//
					cs.setString(19, V_USR_ID);//
					cs.setString(20, V_TYPE);//
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String DOC_TYPE = jsondata.get("DOC_TYPE") == null ? "" : jsondata.get("DOC_TYPE").toString();
				String DOC_TYPE_NM = jsondata.get("DOC_TYPE_NM") == null ? "" : jsondata.get("DOC_TYPE_NM").toString();
				String DOC_DIV_TYPE1 = jsondata.get("DOC_DIV_TYPE1") == null ? "" : jsondata.get("DOC_DIV_TYPE1").toString();
				String X_ST_VAL1 = jsondata.get("X_ST_VAL1") == null ? "" : jsondata.get("X_ST_VAL1").toString();
				String X_ED_VAL1 = jsondata.get("X_ED_VAL1") == null ? "" : jsondata.get("X_ED_VAL1").toString();
				String Y_ST_VAL1 = jsondata.get("Y_ST_VAL1") == null ? "" : jsondata.get("Y_ST_VAL1").toString();
				String Y_ED_VAL1 = jsondata.get("Y_ED_VAL1") == null ? "" : jsondata.get("Y_ED_VAL1").toString();
				String DOC_DIV_TYPE2 = jsondata.get("DOC_DIV_TYPE2") == null ? "" : jsondata.get("DOC_DIV_TYPE2").toString();
				String X_ST_VAL2 = jsondata.get("X_ST_VAL2") == null ? "" : jsondata.get("X_ST_VAL2").toString();
				String X_ED_VAL2 = jsondata.get("X_ED_VAL2") == null ? "" : jsondata.get("X_ED_VAL2").toString();
				String Y_ST_VAL2 = jsondata.get("Y_ST_VAL2") == null ? "" : jsondata.get("Y_ST_VAL2").toString();
				String Y_ED_VAL2 = jsondata.get("Y_ED_VAL2") == null ? "" : jsondata.get("Y_ED_VAL2").toString();
				String DOC_DIV_TYPE3 = jsondata.get("DOC_DIV_TYPE3") == null ? "" : jsondata.get("DOC_DIV_TYPE3").toString();
				String X_ST_VAL3 = jsondata.get("X_ST_VAL3") == null ? "" : jsondata.get("X_ST_VAL3").toString();
				String X_ED_VAL3 = jsondata.get("X_ED_VAL3") == null ? "" : jsondata.get("X_ED_VAL3").toString();
				String Y_ST_VAL3 = jsondata.get("Y_ST_VAL3") == null ? "" : jsondata.get("Y_ST_VAL3").toString();
				String Y_ED_VAL3 = jsondata.get("Y_ED_VAL3") == null ? "" : jsondata.get("Y_ED_VAL3").toString();


				cs = dw_conn.prepareCall("call USP_B_OCR_DOC_H_HSPF_MGM(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, DOC_TYPE);//
				cs.setString(3, DOC_TYPE_NM);//
				cs.setString(4, DOC_DIV_TYPE1);//
				cs.setString(5, X_ST_VAL1);//
				cs.setString(6, X_ED_VAL1);//
				cs.setString(7, Y_ST_VAL1);//
				cs.setString(8, Y_ED_VAL1);//
				cs.setString(9, DOC_DIV_TYPE2);//
				cs.setString(10, X_ST_VAL2);//
				cs.setString(11, X_ED_VAL2);//
				cs.setString(12, Y_ST_VAL2);//
				cs.setString(13, Y_ED_VAL2);//
				cs.setString(14, DOC_DIV_TYPE3);//
				cs.setString(15, X_ST_VAL3);//
				cs.setString(16, X_ED_VAL3);//
				cs.setString(17, Y_ST_VAL3);//
				cs.setString(18, Y_ED_VAL3);//
				cs.setString(19, V_USR_ID);//
				cs.setString(20, V_TYPE);//
				cs.executeQuery();
			}
		}

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (rs != null) try {
			rs.close();
		} catch (SQLException ex) {}
		if (dw_stmt != null) try {
			dw_stmt.close();
		} catch (SQLException ex) {}
		if (dw_conn != null) try {
			dw_conn.close();
		} catch (SQLException ex) {}
	}
%>



