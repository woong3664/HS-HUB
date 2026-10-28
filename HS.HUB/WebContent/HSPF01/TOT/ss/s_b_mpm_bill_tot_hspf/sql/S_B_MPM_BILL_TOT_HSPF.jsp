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
		String V_IV_TYPE = request.getParameter("V_IV_TYPE") == null ? "" : request.getParameter("V_IV_TYPE").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_B_MPM_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 
			cs.setString(2, V_TYPE);//V_TYPE 
			cs.setString(3, V_YYYYMM);//V_YYYYMM 
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM 
			cs.setString(6, V_IV_TYPE);//V_IV_TYPE 
			cs.setString(7, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(8, "");//V_MP_NO 
			cs.setString(9, "");//V_MP_SEQ
			cs.setString(10, "");//V_S_PRC 
			cs.setString(11, "");//V_S_LOC_PRC 
			cs.setString(12, "");//V_REMARK 
			cs.setString(13, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(14);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("MP_NO", rs.getString("MP_NO"));
				subObject.put("MP_SEQ", rs.getString("MP_SEQ"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("M_PRC", rs.getString("M_PRC"));
				subObject.put("S_PRC", rs.getString("S_PRC"));
				subObject.put("M_LOC_PRC", rs.getString("M_LOC_PRC"));
				subObject.put("S_LOC_PRC", rs.getString("S_LOC_PRC"));
				subObject.put("MARGIN_AMT", rs.getString("MARGIN_AMT"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("ITEM_GROUP_NM", rs.getString("ITEM_GROUP_NM"));
				subObject.put("IV_TYPE2", rs.getString("IV_TYPE2"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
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
			cs = conn.prepareCall("call USP_003_S_B_MPM_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 
			cs.setString(2, V_TYPE);//V_TYPE 
			cs.setString(3, V_YYYYMM);//V_YYYYMM 
			cs.setString(4, "");//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "");//V_IV_TYPE 
			cs.setString(7, V_S_BP_CD);//V_S_BP_CD 
			cs.setString(8, "");//V_MP_NO 
			cs.setString(9, "");//V_MP_SEQ
			cs.setString(10, "");//V_S_PRC 
			cs.setString(11, "");//V_S_LOC_PRC 
			cs.setString(12, "");//V_REMARK 
			cs.setString(13, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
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
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					String V_MP_NO = hashMap.get("MP_NO") == null ? "" : hashMap.get("MP_NO").toString();
					String V_MP_SEQ = hashMap.get("MP_SEQ") == null ? "" : hashMap.get("MP_SEQ").toString();
					String V_S_PRC = hashMap.get("S_PRC") == null ? "" : hashMap.get("S_PRC").toString();
					String V_S_LOC_PRC = hashMap.get("S_LOC_PRC") == null ? "" : hashMap.get("S_LOC_PRC").toString();

					cs = conn.prepareCall("call USP_003_S_B_MPM_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 
					cs.setString(2, V_TYPE);//V_TYPE 
					cs.setString(3, V_YYYYMM);//V_YYYYMM 
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
					cs.setString(5, V_ITEM_NM);//V_ITEM_NM 
					cs.setString(6, V_IV_TYPE);//V_IV_TYPE 
					cs.setString(7, V_S_BP_CD);//V_S_BP_CD 
					cs.setString(8, V_MP_NO);//V_MP_NO 
					cs.setString(9, V_MP_SEQ);//V_MP_SEQ
					cs.setString(10, V_S_PRC);//V_S_PRC 
					cs.setString(11, V_S_LOC_PRC);//V_S_LOC_PRC 
					cs.setString(12, V_REMARK);//V_REMARK 
					cs.setString(13, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("success");
					pw.flush();
					pw.close();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				String V_MP_NO = jsondata.get("MP_NO") == null ? "" : jsondata.get("MP_NO").toString();
				String V_MP_SEQ = jsondata.get("MP_SEQ") == null ? "" : jsondata.get("MP_SEQ").toString();
				String V_S_PRC = jsondata.get("S_PRC") == null ? "" : jsondata.get("S_PRC").toString();
				String V_S_LOC_PRC = jsondata.get("S_LOC_PRC") == null ? "" : jsondata.get("S_LOC_PRC").toString();
				
				cs = conn.prepareCall("call USP_003_S_B_MPM_BILL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 
				cs.setString(2, V_TYPE);//V_TYPE 
				cs.setString(3, V_YYYYMM);//V_YYYYMM 
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
				cs.setString(5, V_ITEM_NM);//V_ITEM_NM 
				cs.setString(6, V_IV_TYPE);//V_IV_TYPE 
				cs.setString(7, V_S_BP_CD);//V_S_BP_CD 
				cs.setString(8, V_MP_NO);//V_MP_NO 
				cs.setString(9, V_MP_SEQ);//V_MP_SEQ
				cs.setString(10, V_S_PRC);//V_S_PRC 
				cs.setString(11, V_S_LOC_PRC);//V_S_LOC_PRC 
				cs.setString(12, V_REMARK);//V_REMARK 
				cs.setString(13, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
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


