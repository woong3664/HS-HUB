<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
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
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_TITLE = request.getParameter("V_TITLE") == null ? "" : request.getParameter("V_TITLE");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC") == null ? "" : request.getParameter("V_MAIL_CC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT1 = request.getParameter("V_MAIL_CONTENT1") == null ? "" : request.getParameter("V_MAIL_CONTENT1");
		String V_MAIL_CONTENT2 = request.getParameter("V_MAIL_CONTENT2") == null ? "" : request.getParameter("V_MAIL_CONTENT2");

		if (V_TYPE.equals("LIST")) {
			cs = conn.prepareCall("call USP_M_PO_MAIL_BASE(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, "");//V_TITLE
			cs.setString(4, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(5, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(6, "");//V_MAIL_ADDR
			cs.setString(7, "");//V_MAIL_CC
			cs.setString(8, "");//V_MAIL_TITLE
			cs.setString(9, "");//V_MAIL_CONTENT1
			cs.setString(10, "");//V_MAIL_CONTENT2
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(11);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("IDX", rs.getString("IDX"));
				subObject.put("TITLE", rs.getString("TITLE"));
				subObject.put("MAIL_ADDR", rs.getString("MAIL_ADDR"));
				subObject.put("MAIL_CC", rs.getString("MAIL_CC"));
				jsonArray.add(subObject);
			}
		} else if (V_TYPE.equals("ADDR")) {
			cs = conn.prepareCall("call USP_M_PO_MAIL_BASE(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, "");//V_TITLE
			cs.setString(4, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(5, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(6, "");//V_MAIL_ADDR
			cs.setString(7, "");//V_MAIL_CC
			cs.setString(8, "");//V_MAIL_TITLE
			cs.setString(9, "");//V_MAIL_CONTENT1
			cs.setString(10, "");//V_MAIL_CONTENT2
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(11);
			while (rs.next()) {
				String email = rs.getString("MAIL_ADDR");
				String[] email_addr = email.split(",");
				
				for (int i = 0; i < email_addr.length; i++) {
					subObject = new JSONObject();
					subObject.put("DTL_CD", email_addr[i]);
					subObject.put("DTL_NM", email_addr[i]);
					jsonArray.add(subObject);
				}
			}
		} else if (V_TYPE.equals("CC")) {
			cs = conn.prepareCall("call USP_M_PO_MAIL_BASE(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, "");//V_TITLE
			cs.setString(4, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(5, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(6, "");//V_MAIL_ADDR
			cs.setString(7, "");//V_MAIL_CC
			cs.setString(8, "");//V_MAIL_TITLE
			cs.setString(9, "");//V_MAIL_CONTENT1
			cs.setString(10, "");//V_MAIL_CONTENT2
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(11);
			while (rs.next()) {
				String email = rs.getString("MAIL_CC");
				String[] email_addr = email.split(",");
				
				for (int i = 0; i < email_addr.length; i++) {
					subObject = new JSONObject();
					subObject.put("DTL_CD", email_addr[i]);
					subObject.put("DTL_NM", email_addr[i]);
					jsonArray.add(subObject);
				}
			}
		} else {
			cs = conn.prepareCall("call USP_M_PO_MAIL_BASE(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_TITLE);//V_TITLE
			cs.setString(4, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(5, V_USR_ID);//V_MGM_USR_ID = V_USR_ID
			cs.setString(6, V_MAIL_ADDR);//V_MAIL_ADDR
			cs.setString(7, V_MAIL_CC);//V_MAIL_CC
			cs.setString(8, V_MAIL_TITLE);//V_MAIL_TITLE
			cs.setString(9, V_MAIL_CONTENT1);//V_MAIL_CONTENT1
			cs.setString(10, V_MAIL_CONTENT2);//V_MAIL_CONTENT2
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
		}
		
		jsonObject.put("success", true);
		jsonObject.put("resultList", jsonArray);

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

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



