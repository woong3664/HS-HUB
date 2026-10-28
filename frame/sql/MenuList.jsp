<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="java.sql.*"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	try {
		JSONObject jsonTreeRootObject = new JSONObject();
		JSONObject jsonTreeObject = null;
		JSONArray jsonTreeChildrenArray = new JSONArray();
		JSONObject jsonTreeChildrenObject = null;
		JSONArray jsonArray = new JSONArray();
		JSONObject subObject = null;
		JSONObject jsonObject = new JSONObject();

		jsonTreeObject = new JSONObject();
		String click_node = request.getParameter("node");

// 		System.out.println("click_node" + click_node);

		String sql = "";
		sql = "SELECT  C.PGM_ID, C.PGM_NM,     C.TYPE  ,     C.LEVELS,                          ";
		sql += "        CASE                                                               ";
		sql += "                WHEN C.FILE_TYPE = 'MENU'                                  ";
		sql += "                THEN '/'                                                   ";
		sql += "                ELSE '/' || D.PGM_PATH || '/' || C.PGM_ID || '.' || C.FILE_TYPE         ";
		sql += "        END PGM_PATH, C.UPPER_PGM_ID, C.LEVELS, C.SEQ, C.IDX, C.PARENT_IDX, ";
		sql += "         (SELECT COUNT(*) FROM Z_PGM_HSPF CX WHERE CX.PARENT_IDX = C.IDX) COUNT  ";
		sql += "		 FROM    Z_USR_INFO_HSPF A                                          ";
		sql += "        LEFT OUTER JOIN Z_AUTH_HSPF B                                      ";
		sql += "        ON      A.ROLE_CD = B.ROLE_CD                                      ";
		sql += "        LEFT OUTER JOIN Z_PGM_HSPF C                                       ";
		sql += "        ON      B.PGM_ID = C.PGM_ID                                        ";
		sql += "        LEFT OUTER JOIN Z_MODULE_HSPF D                                    ";
		sql += "        ON      C.MODULE_CD = D.MODULE_CD                                  ";
		sql += "WHERE   A.USR_ID            = 'admin'                                      ";
		sql += "AND     A.COMP_ID           = 'HSN'                                        ";
		if (!click_node.equals("root")) {
			sql += "AND     C.parent_idx = " + click_node;
		}
		sql += " ORDER BY                                                                   ";
		sql += "       C.IDX, C.PARENT_IDX                                                 ";

		rs = stmt.executeQuery(sql);
		while (rs.next()) {
			subObject = new JSONObject();
			subObject.put("id", rs.getInt("IDX"));
			subObject.put("text", rs.getString("PGM_NM"));
			subObject.put("url", rs.getString("PGM_PATH"));
			//아이콘추가
			if(rs.getString("PGM_ID").equals("BB")) {
				subObject.put("iconCls", "fa-list-ol");  
			} else if (rs.getString("PGM_ID").equals("MM")) {
				subObject.put("iconCls", "fa-shopping-cart");  
			} else if (rs.getString("PGM_ID").equals("SL")) {
				subObject.put("iconCls", "fa-archive");  
			} else if (rs.getString("PGM_ID").equals("SP")) {
				subObject.put("iconCls", "fa-truck");  
			} else if (rs.getString("PGM_ID").equals("SS")) {
				subObject.put("iconCls", "fa-handshake-o");  
			}				
			if (rs.getInt("count") > 0) {
				subObject.put("expanded", true);  
			} else  {
				subObject.put("leaf", true);
			}
			jsonArray.add(subObject);
		}
		jsonObject.put("success", true);
		jsonObject.put("children", jsonArray);

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
		if (rs != null)
			try {
				rs.close();
			} catch (SQLException ex) {
			}
		if (stmt != null)
			try {
				stmt.close();
			} catch (SQLException ex) {
			}
		if (conn != null)
			try {
				conn.close();
			} catch (SQLException ex) {
			}
	}
%>
