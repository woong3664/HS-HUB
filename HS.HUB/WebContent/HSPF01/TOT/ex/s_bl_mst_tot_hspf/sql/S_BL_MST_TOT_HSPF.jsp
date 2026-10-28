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
<%@ page import="java.net.*"%>
<%@ page import="java.io.*"%>
<%@ page import="java.nio.*"%>
<%@ page import="java.lang.reflect.InvocationTargetException"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.Map"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>
<%@ page import="java.nio.file.Path"%>
<%@ page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.Files"%>
<%@ page import="java.nio.file.LinkOption"%>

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
		String V_DN_DT_FR = request.getParameter("V_DN_DT_FR") == null ? "" : request.getParameter("V_DN_DT_FR").toString().substring(0, 10);
		String V_DN_DT_TO = request.getParameter("V_DN_DT_TO") == null ? "" : request.getParameter("V_DN_DT_TO").toString().substring(0, 10);
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO").toUpperCase();
		String V_BL_NO = request.getParameter("V_BL_NO") == null ? "" : request.getParameter("V_BL_NO").toUpperCase();
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();

		if (V_TYPE.equals("SR")) {
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_DN_DT_FR); //V_DN_DT_FR
			cs.setString(4, V_DN_DT_TO); //V_DN_DT_TO
			cs.setString(5, V_S_BP_CD); //V_S_BP_CD 
			cs.setString(6, ""); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, ""); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, V_ITEM_CD); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, V_ITEM_NM); //V_ITEM_NM 
			cs.setString(42, V_INV_NO); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DN_NO", rs.getString("DN_NO"));
				subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("SALE_TYPE", rs.getString("SALE_TYPE"));
				subObject.put("SALE_TYPE_NM", rs.getString("SALE_TYPE_NM"));
				subObject.put("S_PRICE", rs.getString("S_PRICE"));
				subObject.put("PAY_DUR", rs.getString("PAY_DUR"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				
				subObject.put("DISCHGE_PORT", rs.getString("DISCHGE_PORT"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("VESSEL_NM", rs.getString("VESSEL_NM"));
				subObject.put("LOAD_DT", rs.getString("LOAD_DT"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("BL_LOADING_DT", rs.getString("BL_LOADING_DT"));
				subObject.put("CC_DOC_NO", rs.getString("CC_DOC_NO"));
				 
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SH")) {
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_DN_DT_FR
			cs.setString(4, ""); //V_DN_DT_TO
			cs.setString(5, ""); //V_S_BP_CD 
			cs.setString(6, V_BL_NO); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, ""); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, ""); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, ""); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("ORIGIN_CNTRY", rs.getString("ORIGIN_CNTRY"));
				subObject.put("VESSEL_NM", rs.getString("VESSEL_NM"));
				subObject.put("IN_PLAN_DT", rs.getString("IN_PLAN_DT"));
				subObject.put("ETA", rs.getString("ETA"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("DISCHGE_PORT", rs.getString("DISCHGE_PORT"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("SALE_GRP", rs.getString("SALE_GRP"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
				subObject.put("SALE_TYPE", rs.getString("SALE_TYPE"));
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("INVOICE_DT", rs.getString("INVOICE_DT"));
				subObject.put("HS_CODE", rs.getString("HS_CODE"));
				subObject.put("PAY_DUR", rs.getString("PAY_DUR"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T1S")) {
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_DN_DT_FR
			cs.setString(4, ""); //V_DN_DT_TO
			cs.setString(5, ""); //V_S_BP_CD 
			cs.setString(6, ""); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, ""); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, ""); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, V_INV_NO); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("VESSEL", rs.getString("VESSEL"));
				subObject.put("ETA", rs.getString("ETA"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("DISCHGE_PORT", rs.getString("DISCHGE_PORT"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INVOICE_DT", rs.getString("INVOICE_DT"));
				subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
				subObject.put("ED_DT", rs.getString("ED_DT"));
				subObject.put("HS_CODE", rs.getString("HS_CODE"));
				subObject.put("IN_PLAN_DT", rs.getString("IN_PLAN_DT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T2S")) {
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_DN_DT_FR
			cs.setString(4, ""); //V_DN_DT_TO
			cs.setString(5, ""); //V_S_BP_CD 
			cs.setString(6, ""); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, ""); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, ""); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, V_INV_NO); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("CONT_NO", rs.getString("CNTR_NO"));
				//subObject.put("CONT_QTY", rs.getString("CNTR_QTY"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("DN_NO", rs.getString("DN_NO"));
				subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("IH") || V_TYPE.equals("UH")) {

			V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();
			String V_INV_POP_CHANGE = request.getParameter("V_INV_POP_CHANGE") == null ? "" : request.getParameter("V_INV_POP_CHANGE").toUpperCase();
			String V_LOADING_DT = request.getParameter("V_LOADING_DT") == null ? "" : request.getParameter("V_LOADING_DT").substring(0, 10);
			String V_S_BP_CD2 = request.getParameter("V_S_BP_CD2") == null ? "" : request.getParameter("V_S_BP_CD2").toUpperCase();
			String V_VESSEL_NM = request.getParameter("V_VESSEL_NM") == null ? "" : request.getParameter("V_VESSEL_NM").toUpperCase();
			String V_IN_TERMS = request.getParameter("V_IN_TERMS") == null ? "" : request.getParameter("V_IN_TERMS").toUpperCase();
			String V_PAY_METH = request.getParameter("V_PAY_METH") == null ? "" : request.getParameter("V_PAY_METH").toUpperCase();
			String V_CUR = request.getParameter("V_CUR") == null ? "" : request.getParameter("V_CUR").toUpperCase();
			String V_XCHG_RT = request.getParameter("V_XCHG_RT") == null ? "" : request.getParameter("V_XCHG_RT").toUpperCase();
// 			String V_ED_DOC_NO = request.getParameter("V_ED_DOC_NO") == null ? "" : request.getParameter("V_ED_DOC_NO").toUpperCase();
// 			String V_ED_DT = request.getParameter("V_ED_DT") == null ? "" : request.getParameter("V_ED_DT").substring(0, 10);
// 			String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO").toUpperCase();
			String V_ORIGIN_CNTRY = request.getParameter("V_ORIGIN_CNTRY") == null ? "" : request.getParameter("V_ORIGIN_CNTRY").toUpperCase();
			String V_IN_PLAN_DT = request.getParameter("V_IN_PLAN_DT") == null ? "" : request.getParameter("V_IN_PLAN_DT").substring(0, 10);
			String V_ETA = request.getParameter("V_ETA") == null ? "" : request.getParameter("V_ETA").substring(0, 10);
			String V_ETD = request.getParameter("V_ETD") == null ? "" : request.getParameter("V_ETD").substring(0, 10);
			String V_DISCHGE_PORT = request.getParameter("V_DISCHGE_PORT") == null ? "" : request.getParameter("V_DISCHGE_PORT").toUpperCase();
			String V_LOADING_PORT = request.getParameter("V_LOADING_PORT") == null ? "" : request.getParameter("V_LOADING_PORT").toUpperCase();
			String V_SALE_GRP = request.getParameter("V_SALE_GRP") == null ? "" : request.getParameter("V_SALE_GRP").toUpperCase();
			String V_SALE_TYPE = request.getParameter("V_SALE_TYPE") == null ? "" : request.getParameter("V_SALE_TYPE").toUpperCase();
			String V_HS_CODE = request.getParameter("V_HS_CODE") == null ? "" : request.getParameter("V_HS_CODE").toUpperCase();
			String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO").toUpperCase();
			V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO").toUpperCase();
			String V_INVOICE_DT = request.getParameter("V_INVOICE_DT") == null ? "" : request.getParameter("V_INVOICE_DT").toString().substring(0, 10);
			
			//String invoice_no_old = "";
			//String flag = "N";
			
			/* if(V_TYPE.equals("UH")) {
				String sql = "";
				sql += " SELECT NVL(INVOICE_NO,'') INVOICE_NO FROM S_BL_HDR_TOT_HSPF ";
				sql += " WHERE BL_NO='" + V_BL_NO + "' AND COMP_ID = 'HSN' ";

				rs = stmt.executeQuery(sql);
				while (rs.next()) {
					invoice_no_old = rs.getString("INVOICE_NO");
				}
				if(!invoice_no_old.equals(V_INVOICE_NO)) {
					flag = "Y";
				}
			} */

			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_DN_DT_FR
			cs.setString(4, ""); //V_DN_DT_TO
			cs.setString(5, V_S_BP_CD2); //V_S_BP_CD 
			cs.setString(6, V_BL_NO); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, V_BL_DOC_NO); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, V_LOADING_DT); //V_LOADING_DT
			cs.setString(11, V_VESSEL_NM); //V_VESSEL_NM 
			cs.setString(12, V_LOADING_PORT); //V_LOADING_PORT
			cs.setString(13, V_DISCHGE_PORT); //V_DISCHGE_PORT
			cs.setString(14, V_ETA); //V_ETA
			cs.setString(15, V_ETD); //V_ETD
			cs.setString(16, V_IN_TERMS); //V_IN_TERMS
			cs.setString(17, V_CUR); //V_CUR
			cs.setString(18, V_XCHG_RT); //V_XCHG_RT
			cs.setString(19, V_SALE_GRP); //V_SALE_GRP
			cs.setString(20, V_IN_PLAN_DT); //V_IN_PLAN_DT
			cs.setString(21, V_INVOICE_NO); //V_INVOICE_NO
			cs.setString(22, V_ORIGIN_CNTRY); //V_ORIGIN_CNTRY
			cs.setString(23, ""); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, V_SALE_TYPE); //V_SALE_TYPE
			cs.setString(38, V_INVOICE_DT); //V_INVOICE_DT
			cs.setString(39, V_HS_CODE); //V_HS_CODE
			cs.setString(40, V_PAY_METH); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, V_INV_NO); //V_INV_NO 
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(36);
			String res = "";
			if (rs.next()) {
				res = rs.getString("res");
			}
			
			if(!res.equals("UPDATE")) {
				V_BL_NO = res;
			}
			
			String file_nm = "";
			String file_nm_in_system = "";
			
			if(V_INV_POP_CHANGE.equals("Y") && !V_COMP_ID.equals("HSMRO") && V_TYPE.equals("UH")) {
				//e_cs = e_conn.prepareCall("{call USP_S_BL_DOC_FILE_UPLOAD_ERP(?,?,?,?)}");
				//e_cs.setString(1, "D");
				//e_cs.setString(2, V_BL_NO);
				//e_cs.setString(3, "INV");
				//e_cs.setString(4, V_USR_ID);
				//e_cs.execute();
				
				cs = conn.prepareCall("call USP_003_S_BL_MST_FILE_TOT_HSPF(?,?,?,?,?,?,?,?)");
				cs.setString(1, "R_INV");
				cs.setString(2, V_COMP_ID);
				cs.setString(3, V_BL_NO);
				cs.setString(4, "");
				cs.setString(5, "");
				cs.setString(6, "");
				cs.setString(7, V_USR_ID);
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID); //V_COMP_ID 
				cs.setString(2, "DD_INV"); //V_TYPE
				cs.setString(3, ""); //V_DN_DT_FR
				cs.setString(4, ""); //V_DN_DT_TO
				cs.setString(5, ""); //V_S_BP_CD 
				cs.setString(6, V_BL_NO); //V_BL_NO
				cs.setString(7, ""); //V_ED_DOC_NO 
				cs.setString(8, V_BL_DOC_NO); //V_BL_DOC_NO 
				cs.setString(9, ""); //V_ED_DT
				cs.setString(10, ""); //V_LOADING_DT
				cs.setString(11, ""); //V_VESSEL_NM 
				cs.setString(12, ""); //V_LOADING_PORT
				cs.setString(13, ""); //V_DISCHGE_PORT
				cs.setString(14, ""); //V_ETA
				cs.setString(15, ""); //V_ETD
				cs.setString(16, ""); //V_IN_TERMS
				cs.setString(17, ""); //V_CUR
				cs.setString(18, ""); //V_XCHG_RT
				cs.setString(19, ""); //V_SALE_GRP
				cs.setString(20, ""); //V_IN_PLAN_DT
				cs.setString(21, ""); //V_INVOICE_NO
				cs.setString(22, ""); //V_ORIGIN_CNTRY
				cs.setString(23, ""); //V_ITEM_CD 
				cs.setString(24, ""); //V_BL_SEQ
				cs.setString(25, ""); //V_QTY
				cs.setString(26, ""); //V_PRC
				cs.setString(27, ""); //V_DOC_AMT 
				cs.setString(28, ""); //V_LOC_AMT 
				cs.setString(29, ""); //V_VAT_TYPE
				cs.setString(30, ""); //V_VAT_AMT 
				cs.setString(31, ""); //V_DN_NO
				cs.setString(32, ""); //V_DN_SEQ
				cs.setString(33, ""); //V_CONT_NO 
				cs.setString(34, ""); //V_CONT_QTY
				cs.setString(35, V_USR_ID); //V_USR_ID
				cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(37, ""); //V_SALE_TYPE
				cs.setString(38, ""); //V_INVOICE_DT
				cs.setString(39, ""); //V_HS_CODE
				cs.setString(40, ""); //V_PAY_METH
				cs.setString(41, ""); //V_ITEM_NM 
				cs.setString(42, ""); //V_INV_NO 
				cs.executeQuery();
			}
			
			if(V_TYPE.equals("IH") || (V_INV_POP_CHANGE.equals("Y") && !V_COMP_ID.equals("HSMRO") && V_TYPE.equals("UH"))) {
				String[] doc_array = {"INV","EXP","BL","INS"};
				
				for(int i=0; i < doc_array.length; i++) {
					String sql = "";
					file_nm = "";
					file_nm_in_system = "";
					
					sql += " SELECT NVL(FILE_NAME,'') FILE_NAME, NVL(FILE_IN_SYSTEM_NM,'') FILE_IN_SYSTEM_NM FROM S_BL_DOC_FILE_TOT_HSPF ";
					sql += " WHERE INV_NO='" + V_INV_NO + "' AND COMP_ID = 'HSN' AND DOC_TYPE = '" + doc_array[i] + "' ";
					sql += " ORDER BY INV_SEQ ";

					rs = stmt.executeQuery(sql);
					while (rs.next()) {
						file_nm = rs.getString("FILE_NAME");
						file_nm_in_system = rs.getString("FILE_IN_SYSTEM_NM");
					}
					
					if(file_nm != null && file_nm_in_system != null) {
						if(!file_nm.equals("") && !file_nm_in_system.equals("")) {
						/* long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
						SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
						String time = sdf2.format(new Date(curr));
						String V_FILE_IN_SYSTEM_NM = V_BL_NO + '_' + time + ".pdf";
						
						Path filePath = Paths.get("/data/tot_pdf/" + file_nm);
					    Path filePathToMove = Paths.get("/data/S_BL_DOC/" + V_FILE_IN_SYSTEM_NM);
					    boolean pathExists = Files.exists(filePath, new LinkOption[] {LinkOption.NOFOLLOW_LINKS}); */
					    //if(pathExists == true) {
					    	//Files.copy(filePath, filePathToMove);
						
							cs = conn.prepareCall("call USP_003_S_BL_MST_FILE_TOT_HSPF(?,?,?,?,?,?,?,?)");
							cs.setString(1, "I");
							cs.setString(2, V_COMP_ID);
							cs.setString(3, V_BL_NO);
							cs.setString(4, doc_array[i]);
							cs.setString(5, file_nm);
							cs.setString(6, file_nm_in_system);
							cs.setString(7, V_USR_ID);
							cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
							cs.executeQuery();
						
							e_cs = e_conn.prepareCall("{call USP_S_BL_DOC_FILE_UPLOAD_ERP(?,?,?,?)}");
							e_cs.setString(1, "I");
							e_cs.setString(2, V_BL_NO);
							e_cs.setString(3, doc_array[i]);
							e_cs.setString(4, V_USR_ID);
							e_cs.execute();
					    //}
					}
					}
				}
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(res);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SP3")) {
			String W_IV_DT_FR = request.getParameter("W_IV_DT_FR") == null ? "" : request.getParameter("W_IV_DT_FR").toUpperCase().substring(0, 10);
			String W_IV_DT_TO = request.getParameter("W_IV_DT_TO") == null ? "" : request.getParameter("W_IV_DT_TO").toUpperCase().substring(0, 10);
			String W_S_BP_NM = request.getParameter("W_S_BP_NM") == null ? "" : request.getParameter("W_S_BP_NM").toUpperCase();
			String W_INVOICE_NO = request.getParameter("W_INVOICE_NO") == null ? "" : request.getParameter("W_INVOICE_NO").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_S_INV_PT_HDR_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 
			cs.setString(2, V_TYPE);//V_TYPE 
			cs.setString(3, "");//V_INV_NO 
			cs.setString(4, "");//V_INV_DT 
			cs.setString(5, "");//V_LC_DOC_NO 
			cs.setString(6, "");//V_LC_DT 
			cs.setString(7, W_S_BP_NM);//V_BP_CD 
			cs.setString(8, "");//V_BL_DOC_NO 
			cs.setString(9, "");//V_LOADING_DT
			cs.setString(10, "");//V_CONSIGNEE
			cs.setString(11, "");//V_BUYER_ADDR 
			cs.setString(12, "");//V_SHIP_MARK 
			cs.setString(13, "");//V_NOTIFY 
			cs.setString(14, "");//V_SELLER 
			cs.setString(15, "");//V_TRANS_TYPE
			cs.setString(16, "");//V_VESSEL 
			cs.setString(17, "");//V_PAY_METH 
			cs.setString(18, "");//V_IN_TERMS 
			cs.setString(19, W_INVOICE_NO);//V_INVOICE_NO 
			cs.setString(20, "");//V_ETD
			cs.setString(21, "");//V_ETA
			cs.setString(22, "");//V_LOADING_PORT
			cs.setString(23, "");//V_DISCHGE_PORT
			cs.setString(24, "");//V_CFM_YN 
			cs.setString(25, "");//V_REMARK 
			cs.setString(26, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(27, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(28, W_IV_DT_FR);//V_IV_DT_FR
			cs.setString(29, W_IV_DT_TO);//V_IV_DT_TO
			cs.setString(30, "");//V_INSUR_AMT
			cs.setString(31, "");//V_TERMINAL
			cs.setString(32, "");//V_CUR
			cs.setString(33, "");//V_CNTR_QTY
			cs.setString(34, "");//V_CNTR_SZTP
			cs.setString(35, "");//V_TITLE
			cs.setString(36, "");//V_OCN_AMT
			cs.setString(37, "");//V_BP_SEQ
			cs.setString(38, "");//V_FORW_BP_CD
			cs.setString(39, "");//V_INS_BP_CD
			cs.setString(40, "");//V_GMTS_BP_CD
			cs.setString(41, "");//V_R_DOC_CONTENT1
			cs.setString(42, "");//V_R_DOC_CONTENT2
			cs.setString(43, "");//V_PARAM1
			cs.setString(44, "");//V_PARAM2
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(27);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("INV_DT", rs.getString("INV_DT"));
				subObject.put("LC_DOC_NO", rs.getString("LC_DOC_NO"));
				subObject.put("LC_DT", rs.getString("LC_DT"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("CONSIGNEE", rs.getString("CONSIGNEE"));
				subObject.put("BUYER_ADDR", rs.getString("BUYER_ADDR"));
				subObject.put("SHIP_MARK", rs.getString("SHIP_MARK"));
				subObject.put("NOTIFY", rs.getString("NOTIFY"));
				subObject.put("SELLER", rs.getString("SELLER"));
				subObject.put("TRANS_TYPE", rs.getString("TRANS_TYPE"));
				subObject.put("TITLE", rs.getString("TITLE"));
				subObject.put("VESSEL", rs.getString("VESSEL"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("ETA", rs.getString("ETA"));
				subObject.put("LOADING_PORT", rs.getString("LOADING_PORT"));
				subObject.put("DISCHGE_PORT", rs.getString("DISCHGE_PORT"));
				subObject.put("CFM_YN", rs.getString("CFM_YN"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			
		} else if (V_TYPE.equals("SP4")) {
			String W_BP_CD = request.getParameter("W_BP_CD") == null ? "" : request.getParameter("W_BP_CD").toUpperCase();
			String W_ITEM_CD = request.getParameter("W_ITEM_CD") == null ? "" : request.getParameter("W_ITEM_CD").toUpperCase();
			String W_QTY = request.getParameter("W_QTY") == null ? "" : request.getParameter("W_QTY").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_DN_DT_FR
			cs.setString(4, ""); //V_DN_DT_TO
			cs.setString(5, W_BP_CD); //V_S_BP_CD 
			cs.setString(6, ""); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, ""); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, W_ITEM_CD); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, W_QTY); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, ""); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("HS_CD", rs.getString("HS_CD"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("AMOUNT", rs.getString("AMOUNT"));
				subObject.put("DN_NO", rs.getString("DN_NO"));
				subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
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

			if (!V_TYPE.equals("V")) {
				if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
					JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

					for (int i = 0; i < jsonAr.size(); i++) {
						HashMap hashMap = (HashMap) jsonAr.get(i);
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
// 						V_BL_NO = hashMap.get("BL_NO") == null ? "" : hashMap.get("BL_NO").toString();
						V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();

						String V_BL_SEQ = hashMap.get("BL_SEQ") == null ? "" : hashMap.get("BL_SEQ").toString();
						String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
						String V_PRC = hashMap.get("PRICE") == null ? "" : hashMap.get("PRICE").toString();
						String V_DOC_AMT = hashMap.get("DOC_AMT") == null ? "" : hashMap.get("DOC_AMT").toString();
						String V_LOC_AMT = hashMap.get("LOC_AMT") == null ? "" : hashMap.get("LOC_AMT").toString();
						String V_VAT_AMT = hashMap.get("VAT_AMT") == null ? "" : hashMap.get("VAT_AMT").toString();
						String V_VAT_TYPE = hashMap.get("VAT_TYPE") == null ? "" : hashMap.get("VAT_TYPE").toString();
						String V_DN_NO = hashMap.get("DN_NO") == null ? "" : hashMap.get("DN_NO").toString();
						String V_DN_SEQ = hashMap.get("DN_SEQ") == null ? "" : hashMap.get("DN_SEQ").toString();
						String V_CONT_NO = hashMap.get("CONT_NO") == null ? "" : hashMap.get("CONT_NO").toString();
						String V_CONT_QTY = hashMap.get("CONT_QTY") == null ? "" : hashMap.get("CONT_QTY").toString();
						
			 			String V_ED_DOC_NO = hashMap.get("ED_DOC_NO") == null ? "" : hashMap.get("ED_DOC_NO").toString();
			 			String V_ED_DT = hashMap.get("ED_DT") == null ? "" : hashMap.get("ED_DT").toString().substring(0, 10);
			 			String V_INVOICE_NO = hashMap.get("INVOICE_NO") == null ? "" : hashMap.get("INVOICE_NO").toString();

						cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID); //V_COMP_ID 
						cs.setString(2, V_TYPE); //V_TYPE
						cs.setString(3, ""); //V_DN_DT_FR
						cs.setString(4, ""); //V_DN_DT_TO
						cs.setString(5, ""); //V_S_BP_CD 
						cs.setString(6, V_BL_NO); //V_BL_NO
						cs.setString(7, V_ED_DOC_NO); //V_ED_DOC_NO 
						cs.setString(8, ""); //V_BL_DOC_NO 
						cs.setString(9, V_ED_DT); //V_ED_DT
						cs.setString(10, ""); //V_LOADING_DT
						cs.setString(11, ""); //V_VESSEL_NM 
						cs.setString(12, ""); //V_LOADING_PORT
						cs.setString(13, ""); //V_DISCHGE_PORT
						cs.setString(14, ""); //V_ETA
						cs.setString(15, ""); //V_ETD
						cs.setString(16, ""); //V_IN_TERMS
						cs.setString(17, ""); //V_CUR
						cs.setString(18, ""); //V_XCHG_RT
						cs.setString(19, ""); //V_SALE_GRP
						cs.setString(20, ""); //V_IN_PLAN_DT
						cs.setString(21, V_INVOICE_NO); //V_INVOICE_NO
						cs.setString(22, ""); //V_ORIGIN_CNTRY
						cs.setString(23, V_ITEM_CD); //V_ITEM_CD 
						cs.setString(24, V_BL_SEQ); //V_BL_SEQ
						cs.setString(25, V_QTY); //V_QTY
						cs.setString(26, V_PRC); //V_PRC
						cs.setString(27, V_DOC_AMT); //V_DOC_AMT 
						cs.setString(28, V_LOC_AMT); //V_LOC_AMT 
						cs.setString(29, V_VAT_TYPE); //V_VAT_TYPE
						cs.setString(30, V_VAT_AMT); //V_VAT_AMT 
						cs.setString(31, V_DN_NO); //V_DN_NO
						cs.setString(32, V_DN_SEQ); //V_DN_SEQ
						cs.setString(33, V_CONT_NO); //V_CONT_NO 
						cs.setString(34, V_CONT_QTY); //V_CONT_QTY
						cs.setString(35, V_USR_ID); //V_USR_ID
						cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(37, ""); //V_SALE_TYPE
						cs.setString(38, ""); //V_INVOICE_DT
						cs.setString(39, ""); //V_HS_CODE
						cs.setString(40, ""); //V_PAY_METH
						cs.setString(41, ""); //V_ITEM_NM 
						cs.setString(42, ""); //V_INV_NO 
						cs.executeQuery();
					}
				} else {
					JSONObject jsondata = JSONObject.fromObject(jsonData);
					V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
// 					V_BL_NO = jsondata.get("BL_NO") == null ? "" : jsondata.get("BL_NO").toString();
					V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
					
					String V_BL_SEQ = jsondata.get("BL_SEQ") == null ? "" : jsondata.get("BL_SEQ").toString();
					String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
					String V_PRC = jsondata.get("PRICE") == null ? "" : jsondata.get("PRICE").toString();
					String V_DOC_AMT = jsondata.get("DOC_AMT") == null ? "" : jsondata.get("DOC_AMT").toString();
					String V_LOC_AMT = jsondata.get("LOC_AMT") == null ? "" : jsondata.get("LOC_AMT").toString();
					String V_VAT_AMT = jsondata.get("VAT_AMT") == null ? "" : jsondata.get("VAT_AMT").toString();
					String V_VAT_TYPE = jsondata.get("VAT_TYPE") == null ? "" : jsondata.get("VAT_TYPE").toString();
					String V_DN_NO = jsondata.get("DN_NO") == null ? "" : jsondata.get("DN_NO").toString();
					String V_DN_SEQ = jsondata.get("DN_SEQ") == null ? "" : jsondata.get("DN_SEQ").toString();
					String V_CONT_NO = jsondata.get("CONT_NO") == null ? "" : jsondata.get("CONT_NO").toString();
					String V_CONT_QTY = jsondata.get("CONT_QTY") == null ? "" : jsondata.get("CONT_QTY").toString();
					
					String V_ED_DOC_NO = jsondata.get("ED_DOC_NO") == null ? "" : jsondata.get("ED_DOC_NO").toString();
		 			String V_ED_DT = jsondata.get("ED_DT") == null ? "" : jsondata.get("ED_DT").toString().substring(0, 10);
		 			String V_INVOICE_NO = jsondata.get("INVOICE_NO") == null ? "" : jsondata.get("INVOICE_NO").toString();

					cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID); //V_COMP_ID 
					cs.setString(2, V_TYPE); //V_TYPE
					cs.setString(3, ""); //V_DN_DT_FR
					cs.setString(4, ""); //V_DN_DT_TO
					cs.setString(5, ""); //V_S_BP_CD 
					cs.setString(6, V_BL_NO); //V_BL_NO
					cs.setString(7, V_ED_DOC_NO); //V_ED_DOC_NO 
					cs.setString(8, ""); //V_BL_DOC_NO 
					cs.setString(9, V_ED_DT); //V_ED_DT
					cs.setString(10, ""); //V_LOADING_DT
					cs.setString(11, ""); //V_VESSEL_NM 
					cs.setString(12, ""); //V_LOADING_PORT
					cs.setString(13, ""); //V_DISCHGE_PORT
					cs.setString(14, ""); //V_ETA
					cs.setString(15, ""); //V_ETD
					cs.setString(16, ""); //V_IN_TERMS
					cs.setString(17, ""); //V_CUR
					cs.setString(18, ""); //V_XCHG_RT
					cs.setString(19, ""); //V_SALE_GRP
					cs.setString(20, ""); //V_IN_PLAN_DT
					cs.setString(21, V_INVOICE_NO); //V_INVOICE_NO
					cs.setString(22, ""); //V_ORIGIN_CNTRY
					cs.setString(23, V_ITEM_CD); //V_ITEM_CD 
					cs.setString(24, V_BL_SEQ); //V_BL_SEQ
					cs.setString(25, V_QTY); //V_QTY
					cs.setString(26, V_PRC); //V_PRC
					cs.setString(27, V_DOC_AMT); //V_DOC_AMT 
					cs.setString(28, V_LOC_AMT); //V_LOC_AMT 
					cs.setString(29, V_VAT_TYPE); //V_VAT_TYPE
					cs.setString(30, V_VAT_AMT); //V_VAT_AMT 
					cs.setString(31, V_DN_NO); //V_DN_NO
					cs.setString(32, V_DN_SEQ); //V_DN_SEQ
					cs.setString(33, V_CONT_NO); //V_CONT_NO 
					cs.setString(34, V_CONT_QTY); //V_CONT_QTY
					cs.setString(35, V_USR_ID); //V_USR_ID
					cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(37, ""); //V_SALE_TYPE
					cs.setString(38, ""); //V_INVOICE_DT
					cs.setString(39, ""); //V_HS_CODE
					cs.setString(40, ""); //V_PAY_METH
					cs.setString(41, ""); //V_ITEM_NM 
					cs.setString(42, ""); //V_INV_NO 
					cs.executeQuery();
				}

				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			}
		} else if (V_TYPE.equals("SD")) {
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, ""); //V_DN_DT_FR
			cs.setString(4, ""); //V_DN_DT_TO
			cs.setString(5, ""); //V_S_BP_CD 
			cs.setString(6, V_BL_NO); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, ""); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, ""); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, ""); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("BL_SEQ", rs.getString("BL_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
				subObject.put("ED_DT", rs.getString("ED_DT"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("VAT_TYPE", rs.getString("VAT_TYPE"));
				subObject.put("VAT_AMT", rs.getString("VAT_AMT"));
				subObject.put("DN_NO", rs.getString("DN_NO"));
				subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
				subObject.put("CONT_QTY", rs.getString("CONT_QTY"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SP")) {
			cs = conn.prepareCall("call USP_003_S_BL_MST_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); //V_COMP_ID 
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_DN_DT_FR); //V_DN_DT_FR
			cs.setString(4, V_DN_DT_TO); //V_DN_DT_TO
			cs.setString(5, V_S_BP_CD); //V_S_BP_CD 
			cs.setString(6, ""); //V_BL_NO
			cs.setString(7, ""); //V_ED_DOC_NO 
			cs.setString(8, V_BL_DOC_NO); //V_BL_DOC_NO 
			cs.setString(9, ""); //V_ED_DT
			cs.setString(10, ""); //V_LOADING_DT
			cs.setString(11, ""); //V_VESSEL_NM 
			cs.setString(12, ""); //V_LOADING_PORT
			cs.setString(13, ""); //V_DISCHGE_PORT
			cs.setString(14, ""); //V_ETA
			cs.setString(15, ""); //V_ETD
			cs.setString(16, ""); //V_IN_TERMS
			cs.setString(17, ""); //V_CUR
			cs.setString(18, ""); //V_XCHG_RT
			cs.setString(19, ""); //V_SALE_GRP
			cs.setString(20, ""); //V_IN_PLAN_DT
			cs.setString(21, ""); //V_INVOICE_NO
			cs.setString(22, ""); //V_ORIGIN_CNTRY
			cs.setString(23, ""); //V_ITEM_CD 
			cs.setString(24, ""); //V_BL_SEQ
			cs.setString(25, ""); //V_QTY
			cs.setString(26, ""); //V_PRC
			cs.setString(27, ""); //V_DOC_AMT 
			cs.setString(28, ""); //V_LOC_AMT 
			cs.setString(29, ""); //V_VAT_TYPE
			cs.setString(30, ""); //V_VAT_AMT 
			cs.setString(31, ""); //V_DN_NO
			cs.setString(32, ""); //V_DN_SEQ
			cs.setString(33, ""); //V_CONT_NO 
			cs.setString(34, ""); //V_CONT_QTY
			cs.setString(35, V_USR_ID); //V_USR_ID
			cs.registerOutParameter(36, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(37, ""); //V_SALE_TYPE
			cs.setString(38, ""); //V_INVOICE_DT
			cs.setString(39, ""); //V_HS_CODE
			cs.setString(40, ""); //V_PAY_METH
			cs.setString(41, ""); //V_ITEM_NM 
			cs.setString(42, V_INV_NO); //V_INV_NO 
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(36);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("IN_TERMS_NM", rs.getString("IN_TERMS_NM"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("XCHG_RT", rs.getString("XCHG_RT"));
// 				subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
// 				subObject.put("ED_DT", rs.getString("ED_DT"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("SALE_TYPE", rs.getString("SALE_TYPE"));
				subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

	} else if (V_TYPE.equals("I") || V_TYPE.equals("D")) {

		
		cs = conn.prepareCall("call USP_003_A_TEMP_EB_FR_TOT(?,?,?,?,?)");

		cs.setString(1, V_COMP_ID);//V_COMP_ID
		cs.setString(2, V_TYPE);//V_TYPE
		cs.setString(3, V_BL_NO);//V_BL_NO
		cs.setString(4, V_USR_ID);//V_BL_SEQ
		cs.registerOutParameter(5, com.tmax.tibero.TbTypes.CURSOR);
		cs.executeQuery();

		rs = (ResultSet) cs.getObject(5);

		String V_TEMP_GL_NO = "";
		if (rs.next()) {
			V_TEMP_GL_NO = rs.getString("V_TEMP_GL_NO");
		}

		if (V_TEMP_GL_NO.contains("TG")) {
			/*애니링크 시작*/
				JSONObject anyObject = new JSONObject();
				JSONArray anyArray = new JSONArray();
				JSONObject anySubObject = new JSONObject();

				URL url = null;
				
				if(V_TYPE.equals("I")){
					cs = conn.prepareCall("call USP_A_AR_MST_HSPF(?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, "TS");//V_TYPE
					cs.setString(3, "");//V_DEPT_CD
					cs.setString(4, V_BL_NO);//V_REF_NO
					cs.setString(5, V_USR_ID);//V_USR_ID
	 				cs.executeQuery();
 				} else if(V_TYPE.equals("D")){
 					cs = conn.prepareCall("call USP_A_AR_MST_HSPF(?,?,?,?,?)");
 					cs.setString(1, V_COMP_ID);//V_COMP_ID
 					cs.setString(2, "D");//V_TYPE
 					cs.setString(3, "");//V_DEPT_CD
 					cs.setString(4, V_BL_NO);//V_REF_NO
 					cs.setString(5, V_USR_ID);//V_USR_ID
 					cs.executeQuery();
 				}
				
				if (V_TYPE.equals("I")) { //확정
					url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_insert");
				} else if (V_TYPE.equals("D")) { //확정취소
					url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_cancel");
				}

				URLConnection con = url.openConnection();
				con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
				con.setDoOutput(true);

				anySubObject.put("V_TEMP_GL_NO", V_TEMP_GL_NO);
				anySubObject.put("V_USR_ID", V_USR_ID);
				anySubObject.put("V_DB_ID", "sa");
				anySubObject.put("V_DB_PW", "hsnadmin");

				anyArray.add(anySubObject);
				anyObject.put("data", anyArray);
				String parameter = anyObject + "";

				OutputStreamWriter wr = new OutputStreamWriter(con.getOutputStream());
				wr.write(parameter);
				wr.flush();

				BufferedReader rd = null;

				rd = new BufferedReader(new InputStreamReader(con.getInputStream(), "UTF-8"));
				String line = null;
				String result = null;
				while ((line = rd.readLine()) != null) {
					result = URLDecoder.decode(line, "UTF-8");
				}

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(result);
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
		if (rs != null) try {
			rs.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
		//MSSQL
		if (e_cs != null) try {
			e_cs.close();
		} catch (SQLException ex) {}
		if (e_rs != null) try {
			e_rs.close();
		} catch (SQLException ex) {}
		if (e_stmt != null) try {
			e_stmt.close();
		} catch (SQLException ex) {}
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>


