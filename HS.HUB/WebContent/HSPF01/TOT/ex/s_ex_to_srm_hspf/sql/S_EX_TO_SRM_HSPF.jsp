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
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ page import="java.net.*"%>
<%@ page import="java.io.*"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	JSONObject anyObject = new JSONObject();
	JSONArray anyArray = new JSONArray();
	JSONObject anySubObject = new JSONObject();

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_DN_DT_FR = request.getParameter("V_DN_DT_FR") == null ? "" : request.getParameter("V_DN_DT_FR").substring(0, 10);
		String V_DN_DT_TO = request.getParameter("V_DN_DT_TO") == null ? "" : request.getParameter("V_DN_DT_TO").substring(0, 10);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_ASN_NO = request.getParameter("V_ASN_NO") == null ? "" : request.getParameter("V_ASN_NO");
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO");
		String V_CONT_NO = request.getParameter("V_CONT_NO") == null ? "" : request.getParameter("V_CONT_NO");
		String V_SRM_DLV_NO = request.getParameter("V_SRM_DLV_NO") == null ? "" : request.getParameter("V_SRM_DLV_NO");
		String V_CHECK = request.getParameter("V_CHECK") == null ? "" : request.getParameter("V_CHECK");

		/*조회*/
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_EX_TO_SRM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT_FR);//V_DN_DT_FR
			cs.setString(4, V_DN_DT_TO);//V_DN_DT_TO
			cs.setString(5, V_BP_CD);//V_BP_CD
			cs.setString(6, V_ASN_NO);//V_ASN_NO
			cs.setString(7, "");//V_SL_CD
			cs.setString(8, "");//V_SRM_NO
			cs.setString(9, V_INV_NO);//V_INV_NO
			cs.setString(10, V_CONT_NO);//V_CONT_NO
			cs.setString(11, "");//V_TMP4
			cs.setString(12, "");//V_TMP5
			cs.setString(13, V_CHECK);//V_CHECK
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("ASN_NO", rs.getString("ASN_NO"));
				subObject.put("SRM_DLV_NO", rs.getString("SRM_DLV_NO"));
				subObject.put("IF_YN", rs.getString("IF_YN"));
				subObject.put("CUST_PO_NO", rs.getString("CUST_PO_NO"));
				subObject.put("CUST_PO_SEQ", rs.getString("CUST_PO_SEQ"));
				
				subObject.put("ORD_QTY", rs.getString("ORD_QTY"));
				subObject.put("IF_QTY", rs.getString("IF_QTY"));
				subObject.put("ERROR_YN", rs.getString("ERROR_YN"));
// 				subObject.put("BOX_BC_NO", rs.getString("BOX_BC_NO"));
// 				subObject.put("DN_NO", rs.getString("DN_NO"));
// 				subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("BOX_CHECK")) {
			
			// 일부  출고된 후 출고하는거면 데이터보고 쿼리 조정 필요함
			String sql = "";
			sql += " SELECT BOX_BC_NO                     ";
			sql += " FROM S_DN_DIREC_BC_BOX_SEND_CHECK    ";
			sql += " WHERE BOX_BC_NO IN (                 ";
			sql += "	SELECT B.BOX_BC_NO                  ";
			sql += "	FROM S_INVOICE_HSNA_HDR A INNER JOIN S_INVOICE_HSNA_DTL B ON A.INV_MGM_NO = B.INV_MGM_NO      ";
			sql += "	WHERE A.INV_NO = '" + V_INV_NO + "' ";
			sql += " ) GROUP BY BOX_BC_NO;                  ";
			
			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BOX_BC_NO", rs.getString("BOX_BC_NO"));
				jsonArray.add(subObject);
			}
			
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("MAKE_SRM_DLV_NO")) {
			cs = conn.prepareCall("call USP_003_S_EX_TO_SRM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DN_DT_FR);//V_DN_DT_FR
			cs.setString(4, "");//V_DN_DT_TO
			cs.setString(5, "");//V_BP_CD
			cs.setString(6, "");//V_ASN_NO
			cs.setString(7, "");//V_SL_CD
			cs.setString(8, "");//V_TMP1
			cs.setString(9, V_INV_NO);//V_INV_NO
			cs.setString(10, "");//V_TMP3
			cs.setString(11, "");//V_TMP4
			cs.setString(12, "");//V_TMP5
			cs.setString(13, "");//V_CHECK
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			String SRM_DLV_NO = "";
			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				SRM_DLV_NO = rs.getString("SRM_DLV_NO");
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(SRM_DLV_NO);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("IF")) {
			cs = conn.prepareCall("call USP_003_S_EX_TO_SRM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_DN_DT_FR
			cs.setString(4, "");//V_DN_DT_TO
			cs.setString(5, "");//V_BP_CD
			cs.setString(6, "");//V_ASN_NO
			cs.setString(7, "");//V_SL_CD
			cs.setString(8, V_SRM_DLV_NO);//V_SRM_NO
			cs.setString(9, V_INV_NO);//V_TMP2
			cs.setString(10, "");//V_TMP3
			cs.setString(11, "");//V_TMP4
			cs.setString(12, "");//V_TMP5
			cs.setString(13, "");//V_CHECK
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("HSNM_IF")) {
			cs = conn.prepareCall("call USP_003_S_EX_TO_SRM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_DN_DT_FR
			cs.setString(4, "");//V_DN_DT_TO
			cs.setString(5, "");//V_BP_CD
			cs.setString(6, "");//V_ASN_NO
			cs.setString(7, "");//V_SL_CD
			cs.setString(8, "");//V_SRM_NO
			cs.setString(9, V_INV_NO);//V_INV_NO
			cs.setString(10, "");//V_TMP3
			cs.setString(11, "");//V_TMP4
			cs.setString(12, "");//V_TMP5
			cs.setString(13, "");//V_CHECK
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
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
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
	}
%>




