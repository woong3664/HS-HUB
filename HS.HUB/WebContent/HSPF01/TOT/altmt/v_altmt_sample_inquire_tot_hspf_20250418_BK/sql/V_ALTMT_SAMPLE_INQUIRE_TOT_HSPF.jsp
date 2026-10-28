<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="org.json.simple.parser.JSONParser"%>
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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_MONEY_YN = request.getParameter("V_MONEY_YN") == null ? "" : request.getParameter("V_MONEY_YN").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
		String V_REC_NO = request.getParameter("V_REC_NO") == null ? "" : request.getParameter("V_REC_NO");
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
		if (V_MONEY_YN.equals("T")) V_MONEY_YN = "";

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_INQUIRE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_USR_ID);//V_USR_ID
			cs.setString(4, V_MONEY_YN);//V_MONEY_YN
			cs.setString(5, V_ITEM_CD);//V_ITEM_CD
			cs.setString(6, "");//V_REC_NO
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(8, "");//V_EMP_TYPE
			cs.setString(9, "");//V_REC_DEPT_CD
			cs.setString(10, "");//V_DUE_DT
			cs.setString(11, "");//V_REC_USR_NM
			cs.setString(12, "");//V_REC_DEPT_NM
			cs.setString(13, "");//V_EMP_NM
			cs.setString(14, "");//V_EMP_NO
			cs.setString(15, "");//V_ADDR
			cs.setString(16, V_ITEM_NM);//V_ITEM_NM
			cs.setString(17, "");//V_GROUP_TYPE_CD
			cs.setString(18, "");//V_DI
			cs.setString(19, "");//V_MAKER
			cs.setString(20, "");//V_BP_CD
			cs.setString(21, "");//V_BP_NM
			cs.setString(22, "");//V_BP_NO
			cs.setString(23, "");//V_POST
			cs.setString(24, "");//V_SAMPLE_AMOUNT
			cs.setString(25, "");//V_PURPOSE
			cs.setString(26, "");//V_REMARK
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(7);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("EMP_TYPE", rs.getString("EMP_TYPE"));
				subObject.put("REC_DEPT_CD", rs.getString("REC_DEPT_CD"));
				subObject.put("DUE_DT", rs.getString("DUE_DT"));
				subObject.put("REC_USR_NM", rs.getString("REC_USR_NM"));
				subObject.put("REC_DEPT_NM", rs.getString("REC_DEPT_NM"));
				subObject.put("EMP_NM", rs.getString("EMP_NM"));
				subObject.put("EMP_NO", rs.getString("EMP_NO"));
				subObject.put("ADDR", rs.getString("ADDR"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("GROUP_TYPE_CD", rs.getString("GROUP_TYPE_CD"));
				subObject.put("DI", rs.getString("DI"));
				subObject.put("MONEY_YN", rs.getString("MONEY_YN"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("BP_NO", rs.getString("BP_NO"));
				subObject.put("POST", rs.getString("POST"));
				subObject.put("SAMPLE_AMOUNT", rs.getString("SAMPLE_AMOUNT"));
				subObject.put("PURPOSE", rs.getString("PURPOSE"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("REC_NO", rs.getString("REC_NO"));
				subObject.put("FILE_CNT", rs.getString("FILE_CNT"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SD")) {
			cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_INQUIRE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_USR_ID);//V_USR_ID
			cs.setString(4, "");//V_MONEY_YN
			cs.setString(5, "");//V_ITEM_CD
			cs.setString(6, V_REC_NO);//V_REC_NO
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(8, "");//V_EMP_TYPE
			cs.setString(9, "");//V_REC_DEPT_CD
			cs.setString(10, "");//V_DUE_DT
			cs.setString(11, "");//V_REC_USR_NM
			cs.setString(12, "");//V_REC_DEPT_NM
			cs.setString(13, "");//V_EMP_NM
			cs.setString(14, "");//V_EMP_NO
			cs.setString(15, "");//V_ADDR
			cs.setString(16, "");//V_ADDR
			cs.setString(17, "");//V_GROUP_TYPE_CD
			cs.setString(18, "");//V_DI
			cs.setString(19, "");//V_MAKER
			cs.setString(20, "");//V_BP_CD
			cs.setString(21, "");//V_BP_NM
			cs.setString(22, "");//V_BP_NO
			cs.setString(23, "");//V_POST
			cs.setString(24, "");//V_SAMPLE_AMOUNT
			cs.setString(25, "");//V_PURPOSE
			cs.setString(26, "");//V_REMARK
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(7);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_EMP_TYPE", rs.getString("EMP_TYPE"));
				subObject.put("S_EMP_NM", rs.getString("EMP_NM"));
				subObject.put("S_DI", rs.getString("DI"));
				subObject.put("S_MONEY_YN", rs.getString("MONEY_YN"));
				subObject.put("S_BP_CD", rs.getString("BP_CD"));
				subObject.put("S_SAMPLE_AMOUNT", rs.getString("SAMPLE_AMOUNT"));
				subObject.put("S_DUE_DT", rs.getString("DUE_DT"));
				subObject.put("EMP_DT", rs.getString("EMP_DT"));
				subObject.put("S_ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("S_ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("D_REC_NO", rs.getString("REC_NO"));
				subObject.put("FIRST_PRICE", rs.getString("FIRST_PRICE"));
				subObject.put("FILE_CNT_CF", rs.getString("FILE_CNT_CF"));
				subObject.put("FILE_CNT_CE", rs.getString("FILE_CNT_CE"));
				subObject.put("FILE_CNT_AF", rs.getString("FILE_CNT_AF"));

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
			JSONObject jsondata = JSONObject.fromObject(jsonData);
			

			V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
			String V_EMP_TYPE = jsondata.get("EMP_TYPE") == null ? "" : jsondata.get("EMP_TYPE").toString();
			String V_REC_DEPT_CD = jsondata.get("REC_DEPT_CD") == null ? "" : jsondata.get("REC_DEPT_CD").toString();
			String V_REC_USR_NM = jsondata.get("REC_USR_NM") == null ? "" : jsondata.get("REC_USR_NM").toString();
			String V_REC_DEPT_NM = jsondata.get("REC_DEPT_NM") == null ? "" : jsondata.get("REC_DEPT_NM").toString();
			String V_DUE_DT = jsondata.get("DUE_DT") == null ? "" : jsondata.get("DUE_DT").toString().toUpperCase().toUpperCase().substring(0, 10);
			String V_EMP_NM = jsondata.get("EMP_NM") == null ? "" : jsondata.get("EMP_NM").toString().toUpperCase();
			String V_EMP_NO = jsondata.get("EMP_NO") == null ? "" : jsondata.get("EMP_NO").toString().toUpperCase();
			String V_ADDR = jsondata.get("ADDR") == null ? "" : jsondata.get("ADDR").toString().toUpperCase();
			V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
			V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString().toUpperCase();
			String V_GROUP_TYPE_CD = jsondata.get("GROUP_TYPE_CD") == null ? "" : jsondata.get("GROUP_TYPE_CD").toString().toUpperCase();
			String V_DI = jsondata.get("DI") == null ? "" : jsondata.get("DI").toString().toUpperCase();
			V_MONEY_YN = jsondata.get("MONEY_YN") == null ? "" : jsondata.get("MONEY_YN").toString().toUpperCase();
			String V_MAKER = jsondata.get("MAKER") == null ? "" : jsondata.get("MAKER").toString().toUpperCase();
			String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString().toUpperCase();
			String V_BP_NM = jsondata.get("BP_NM") == null ? "" : jsondata.get("BP_NM").toString().toUpperCase();
			String V_BP_NO = jsondata.get("BP_NO") == null ? "" : jsondata.get("BP_NO").toString().toUpperCase();
			String V_POST = jsondata.get("POST") == null ? "" : jsondata.get("POST").toString().toUpperCase();
			String V_SAMPLE_AMOUNT = jsondata.get("SAMPLE_AMOUNT") == null ? "" : jsondata.get("SAMPLE_AMOUNT").toString().toUpperCase();
			String V_PURPOSE = jsondata.get("PURPOSE") == null ? "" : jsondata.get("PURPOSE").toString().toUpperCase();
			String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString().toUpperCase();
			V_REC_NO = jsondata.get("REC_NO") == null ? "" : jsondata.get("REC_NO").toString().toUpperCase();

			cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_INQUIRE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_USR_ID);//V_USR_ID
			cs.setString(4, V_MONEY_YN);//V_MONEY_YN
			cs.setString(5, V_ITEM_CD);//V_ITEM_CD
			cs.setString(6, V_REC_NO);//V_REC_NO
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(8, V_EMP_TYPE);//V_EMP_TYPE
			cs.setString(9, V_REC_DEPT_CD);//V_REC_DEPT_CD
			cs.setString(10, V_DUE_DT);//V_DUE_DT
			cs.setString(11, V_REC_USR_NM);//V_REC_USR_NM
			cs.setString(12, V_REC_DEPT_NM);//V_REC_DEPT_NM
			cs.setString(13, V_EMP_NM);//V_EMP_NM
			cs.setString(14, V_EMP_NO);//V_EMP_NO
			cs.setString(15, V_ADDR);//V_ADDR
			cs.setString(16, V_ITEM_NM);//V_ADDR
			cs.setString(17, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
			cs.setString(18, V_DI);//V_DI
			cs.setString(19, V_MAKER);//V_MAKER
			cs.setString(20, V_BP_CD);//V_BP_CD
			cs.setString(21, V_BP_NM);//V_BP_NM
			cs.setString(22, V_BP_NO);//V_BP_NO
			cs.setString(23, V_POST);//V_POST
			cs.setString(24, V_SAMPLE_AMOUNT);//V_SAMPLE_AMOUNT
			cs.setString(25, V_PURPOSE);//V_PURPOSE
			cs.setString(26, V_REMARK);//V_REMARK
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


