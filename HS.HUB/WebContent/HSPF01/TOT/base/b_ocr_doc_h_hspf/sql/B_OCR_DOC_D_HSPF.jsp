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


		if (V_TYPE.equals("POP_S")) {
			String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE").toUpperCase();
			
			cs = dw_conn.prepareCall("call USP_B_OCR_DOC_D_HSPF(?,?,?)");
			cs.setString(1, V_COMP_ID);//
			cs.setString(2, V_DOC_TYPE);//
			cs.registerOutParameter(3, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(3);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("DOC_INT", rs.getString("DOC_INT"));
				subObject.put("FD_NM", rs.getString("FD_NM"));
				subObject.put("X_ST_VAL", rs.getString("X_ST_VAL"));
				subObject.put("X_ED_VAL", rs.getString("X_ED_VAL"));
				subObject.put("Y_ST_VAL", rs.getString("Y_ST_VAL"));
				subObject.put("Y_ED_VAL", rs.getString("Y_ED_VAL"));
				subObject.put("ROW_INDEX", rs.getString("ROW_INDEX"));
				subObject.put("STANDARD_NM", rs.getString("STANDARD_NM"));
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
					
					String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE").toUpperCase();
					
					String DOC_INT = hashMap.get("DOC_INT") == null ? "" : hashMap.get("DOC_INT").toString();
					String FD_NM = hashMap.get("FD_NM") == null ? "" : hashMap.get("FD_NM").toString();
					String X_ST_VAL = hashMap.get("X_ST_VAL") == null ? "" : hashMap.get("X_ST_VAL").toString();
					String X_ED_VAL = hashMap.get("X_ED_VAL") == null ? "" : hashMap.get("X_ED_VAL").toString();
					String Y_ST_VAL = hashMap.get("Y_ST_VAL") == null ? "" : hashMap.get("Y_ST_VAL").toString();
					String Y_ED_VAL = hashMap.get("Y_ED_VAL") == null ? "" : hashMap.get("Y_ED_VAL").toString();
					String ROW_INDEX = hashMap.get("ROW_INDEX") == null ? "" : hashMap.get("ROW_INDEX").toString();
					String STANDARD_NM = hashMap.get("STANDARD_NM") == null ? "" : hashMap.get("STANDARD_NM").toString();

					cs = dw_conn.prepareCall("call USP_B_OCR_DOC_D_HSPF_MGM(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//
					cs.setString(3, V_DOC_TYPE);//
					cs.setString(4, DOC_INT);//
					cs.setString(5, FD_NM);//
					cs.setString(6, X_ST_VAL);//
					cs.setString(7, X_ED_VAL);//
					cs.setString(8, Y_ST_VAL);//
					cs.setString(9, Y_ED_VAL);//
					cs.setString(10, V_USR_ID);//
					cs.setString(11, ROW_INDEX);//
					cs.setString(12, STANDARD_NM);//
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE").toUpperCase();
				
				String DOC_INT = jsondata.get("DOC_INT") == null ? "" : jsondata.get("DOC_INT").toString();
				String FD_NM = jsondata.get("FD_NM") == null ? "" : jsondata.get("FD_NM").toString();
				String X_ST_VAL = jsondata.get("X_ST_VAL") == null ? "" : jsondata.get("X_ST_VAL").toString();
				String X_ED_VAL = jsondata.get("X_ED_VAL") == null ? "" : jsondata.get("X_ED_VAL").toString();
				String Y_ST_VAL = jsondata.get("Y_ST_VAL") == null ? "" : jsondata.get("Y_ST_VAL").toString();
				String Y_ED_VAL = jsondata.get("Y_ED_VAL") == null ? "" : jsondata.get("Y_ED_VAL").toString();
				String ROW_INDEX = jsondata.get("ROW_INDEX") == null ? "" : jsondata.get("ROW_INDEX").toString();
				String STANDARD_NM = jsondata.get("STANDARD_NM") == null ? "" : jsondata.get("STANDARD_NM").toString();

				cs = dw_conn.prepareCall("call USP_B_OCR_DOC_D_HSPF_MGM(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//
				cs.setString(3, V_DOC_TYPE);//
				cs.setString(4, DOC_INT);//
				cs.setString(5, FD_NM);//
				cs.setString(6, X_ST_VAL);//
				cs.setString(7, X_ED_VAL);//
				cs.setString(8, Y_ST_VAL);//
				cs.setString(9, Y_ED_VAL);//
				cs.setString(10, V_USR_ID);//
				cs.setString(11, ROW_INDEX);//
				cs.setString(12, STANDARD_NM);//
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



