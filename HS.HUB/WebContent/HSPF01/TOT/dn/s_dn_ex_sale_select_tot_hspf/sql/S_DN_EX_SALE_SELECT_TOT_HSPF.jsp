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
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_NOT_CFM_DN = request.getParameter("V_NOT_CFM_DN") == null ? "" : request.getParameter("V_NOT_CFM_DN").toUpperCase();
		String V_S_TYPE = request.getParameter("V_S_TYPE") == null ? "" : request.getParameter("V_S_TYPE").toUpperCase();
		String V_SEL_YYMM = request.getParameter("V_SEL_YYMM") == null || request.getParameter("V_SEL_YYMM").equals("") ? "" : request.getParameter("V_SEL_YYMM").toString().replaceAll("-","").substring(0, 6);
		String V_SEL_YY = request.getParameter("V_SEL_YY") == null || request.getParameter("V_SEL_YY").equals("") ? "" : request.getParameter("V_SEL_YY").toString().replaceAll("-","").substring(0, 4);
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "C");//V_TYPE
			cs.setString(3, "");//V_PN_NO
			cs.setString(4, "");//V_PN_SEQ
			cs.setString(5, V_SEL_YYMM.substring(0, 4));//V_YYYY
			cs.setString(6, "");//V_S_BP_CD
			cs.setString(7, "");//V_S_BP_NM
			cs.setString(8, "");//V_M_BP_CD
			cs.setString(9, "");//V_M_BP_NM
			cs.setString(10, "");//V_ITEM_CD
			cs.setString(11, "");//V_ITEM_NM
			cs.setString(12, "");//V_PLAN_M1
			cs.setString(13, "");//V_PLAN_M2
			cs.setString(14, "");//V_PLAN_M3
			cs.setString(15, "");//V_PLAN_M4
			cs.setString(16, "");//V_PLAN_M5
			cs.setString(17, "");//V_PLAN_M6
			cs.setString(18, "");//V_PLAN_M7
			cs.setString(19, "");//V_PLAN_M8
			cs.setString(20, "");//V_PLAN_M9
			cs.setString(21, "");//V_PLAN_M10
			cs.setString(22, "");//V_PLAN_M11
			cs.setString(23, "");//V_PLAN_M12
			cs.setString(24, "");//V_PLAN_M_PRC
			cs.setString(25, "");//V_PLAN_S_PRC
			cs.setString(26, "");//V_ACT_M_PRC
			cs.setString(27, "");//V_ACT_S_PRC
			cs.setString(28, "");//V_NOT_CFM_DN
			cs.setString(29, "");//V_ITEM_GROUP_TYPE
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PN_NO
			cs.setString(4, "");//V_PN_SEQ
			cs.setString(5, V_SEL_YYMM);//V_YYYY
			cs.setString(6, V_S_BP_CD);//V_S_BP_CD
			cs.setString(7, V_S_BP_NM);//V_S_BP_NM
			cs.setString(8, "");//V_M_BP_CD
			cs.setString(9, "");//V_M_BP_NM
			cs.setString(10, V_ITEM_CD);//V_ITEM_CD
			cs.setString(11, V_ITEM_NM);//V_ITEM_NM
			cs.setString(12, "");//V_PLAN_M1
			cs.setString(13, "");//V_PLAN_M2
			cs.setString(14, "");//V_PLAN_M3
			cs.setString(15, "");//V_PLAN_M4
			cs.setString(16, "");//V_PLAN_M5
			cs.setString(17, "");//V_PLAN_M6
			cs.setString(18, "");//V_PLAN_M7
			cs.setString(19, "");//V_PLAN_M8
			cs.setString(20, "");//V_PLAN_M9
			cs.setString(21, "");//V_PLAN_M10
			cs.setString(22, "");//V_PLAN_M11
			cs.setString(23, "");//V_PLAN_M12
			cs.setString(24, "");//V_PLAN_M_PRC
			cs.setString(25, "");//V_PLAN_S_PRC
			cs.setString(26, "");//V_ACT_M_PRC
			cs.setString(27, "");//V_ACT_S_PRC
			cs.setString(28, V_NOT_CFM_DN);//V_NOT_CFM_DN
			cs.setString(29, "");//V_ITEM_GROUP_TYPE
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(31);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PN_NO", rs.getString("PN_NO"));
				subObject.put("PN_SEQ", rs.getString("PN_SEQ"));
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("STACK_DN_QTY", rs.getString("STACK_DN_QTY"));
				subObject.put("STACK_PLAN_QTY", rs.getString("STACK_PLAN_QTY"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PLAN_QTY", rs.getString("PLAN_QTY"));
				subObject.put("ITEM_GROUP_TYPE", rs.getString("ITEM_GROUP_TYPE"));
				subObject.put("TOT_DN_QTY", rs.getString("TOT_DN_QTY"));
				subObject.put("TOT_DN_RATE", rs.getString("TOT_DN_RATE"));
				subObject.put("AVG_DN_YN", rs.getString("AVG_DN_YN"));
				subObject.put("BF_DN_QTY1", rs.getString("BF_DN_QTY1"));
				subObject.put("BF_DN_QTY2", rs.getString("BF_DN_QTY2"));
				subObject.put("BF_DN_QTY3", rs.getString("BF_DN_QTY3"));
				subObject.put("BF_DN_QTY4", rs.getString("BF_DN_QTY4"));
				subObject.put("BF_DN_QTY5", rs.getString("BF_DN_QTY5"));
				subObject.put("PLAN_DN_AMT", rs.getString("PLAN_DN_AMT"));
				subObject.put("ACT_DN_AMT", rs.getString("ACT_DN_AMT"));
				subObject.put("DIF_DN_AMT", rs.getString("DIF_DN_AMT"));
				subObject.put("BILL_PRC", rs.getString("BILL_PRC"));
				subObject.put("PLAN_S_PRC", rs.getString("PLAN_S_PRC"));
				subObject.put("IV_PRC", rs.getString("IV_PRC"));
				subObject.put("PLAN_M_PRC", rs.getString("PLAN_M_PRC"));
				subObject.put("PLAN_DN_PF_AMT", rs.getString("PLAN_DN_PF_AMT"));
				subObject.put("ACT_DN_PF_AMT", rs.getString("ACT_DN_PF_AMT"));
				
				//여기서부터 기대효과 계산
				double plan_xch_rate = Double.parseDouble(rs.getString("PLAN_XCH_RATE"));
				double act_xch_rate = Double.parseDouble(rs.getString("ACT_XCH_RATE"));
				double act_dn_amt = Double.parseDouble(rs.getString("ACT_DN_AMT"));
				double plan_qty = Double.parseDouble(rs.getString("PLAN_QTY"));
				double tot_dn_qty = Double.parseDouble(rs.getString("TOT_DN_QTY"));
				double bill_prc = Double.parseDouble(rs.getString("BILL_PRC"));
				double dif_dn_amt = Double.parseDouble(rs.getString("DIF_DN_AMT"));
				double act_dn_pf_amt = Double.parseDouble(rs.getString("ACT_DN_PF_AMT"));
				double plan_dn_pf_amt = Double.parseDouble(rs.getString("PLAN_DN_PF_AMT"));
				double iv_prc = Double.parseDouble(rs.getString("IV_PRC"));
				
				double pf_amt6 = plan_xch_rate == 0 ? 0 : (act_dn_amt/plan_xch_rate)*(act_xch_rate - plan_xch_rate);
				
				subObject.put("PF_AMT6", String.valueOf(pf_amt6));
				
				double pf_amt7 = plan_xch_rate == 0 ? 0 : (act_dn_pf_amt/plan_xch_rate)*(act_xch_rate - plan_xch_rate);
				
				subObject.put("PF_AMT7", String.valueOf(pf_amt7));
				
				double eo = (tot_dn_qty-plan_qty)*bill_prc;
				double gk = dif_dn_amt == 0 ? 0 : -(eo/dif_dn_amt) * pf_amt6;
				double pf_amt1 = eo + gk;
				
				subObject.put("PF_AMT1", String.valueOf(pf_amt1));
				
				double ec = dif_dn_amt;
				double fa = ec - eo;
				double gw = ec == 0 ? 0 : -(fa/ec) * pf_amt6;
				double pf_amt2 = fa+gw;
				
				subObject.put("PF_AMT2", String.valueOf(pf_amt2));
				
				double pf_amt3 = act_dn_pf_amt - plan_dn_pf_amt;
				
				subObject.put("PF_AMT3", String.valueOf(pf_amt3));
				
				double ju = (tot_dn_qty-plan_qty)*(bill_prc-iv_prc);
				double ji = act_dn_pf_amt-plan_dn_pf_amt;
				double le = ji == 0 ? 0 : -(ju/ji) * pf_amt7;
				double pf_amt4 = ju + le;
				
				subObject.put("PF_AMT4", String.valueOf(pf_amt4));
				
				double kg = ji - ju;
				double lq = ji == 0 ? 0 : -(kg/ji) * pf_amt7;
				double pf_amt5 = kg + lq;
				
				subObject.put("PF_AMT5", String.valueOf(pf_amt5));
				
				/* subObject.put("QTY1", rs.getString("QTY1"));
				subObject.put("QTY2", rs.getString("QTY2"));
				subObject.put("QTY3", rs.getString("QTY3"));
				subObject.put("QTY4", rs.getString("QTY4"));
				subObject.put("QTY5", rs.getString("QTY5"));
				subObject.put("QTY6", rs.getString("QTY6"));
				subObject.put("QTY7", rs.getString("QTY7"));
				subObject.put("QTY8", rs.getString("QTY8"));
				subObject.put("QTY9", rs.getString("QTY9"));
				subObject.put("QTY10", rs.getString("QTY10"));
				subObject.put("QTY11", rs.getString("QTY11"));
				subObject.put("QTY12", rs.getString("QTY12"));
				subObject.put("QTY13", rs.getString("QTY13"));
				subObject.put("QTY14", rs.getString("QTY14"));
				subObject.put("QTY15", rs.getString("QTY15"));
				subObject.put("QTY16", rs.getString("QTY16"));
				subObject.put("QTY17", rs.getString("QTY17"));
				subObject.put("QTY18", rs.getString("QTY18"));
				subObject.put("QTY19", rs.getString("QTY19"));
				subObject.put("QTY20", rs.getString("QTY20"));
				subObject.put("QTY21", rs.getString("QTY21"));
				subObject.put("QTY22", rs.getString("QTY22"));
				subObject.put("QTY23", rs.getString("QTY23"));
				subObject.put("QTY24", rs.getString("QTY24"));
				subObject.put("QTY25", rs.getString("QTY25"));
				subObject.put("QTY26", rs.getString("QTY26"));
				subObject.put("QTY27", rs.getString("QTY27"));
				subObject.put("QTY28", rs.getString("QTY28"));
				subObject.put("QTY29", rs.getString("QTY29"));
				subObject.put("QTY30", rs.getString("QTY30"));
				subObject.put("QTY31", rs.getString("QTY31")); */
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
			String V_PN_NO = request.getParameter("V_PN_NO") == null ? "" : request.getParameter("V_PN_NO").toUpperCase();
			String V_PN_SEQ = request.getParameter("V_PN_SEQ") == null ? "" : request.getParameter("V_PN_SEQ").toUpperCase();
			
			cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_PN_NO);//V_PN_NO
			cs.setString(4, V_PN_SEQ);//V_PN_SEQ
			cs.setString(5, V_SEL_YYMM);//V_YYYY
			cs.setString(6, "");//V_S_BP_CD
			cs.setString(7, "");//V_S_BP_NM
			cs.setString(8, "");//V_M_BP_CD
			cs.setString(9, "");//V_M_BP_NM
			cs.setString(10, "");//V_ITEM_CD
			cs.setString(11, "");//V_ITEM_NM
			cs.setString(12, "");//V_PLAN_M1
			cs.setString(13, "");//V_PLAN_M2
			cs.setString(14, "");//V_PLAN_M3
			cs.setString(15, "");//V_PLAN_M4
			cs.setString(16, "");//V_PLAN_M5
			cs.setString(17, "");//V_PLAN_M6
			cs.setString(18, "");//V_PLAN_M7
			cs.setString(19, "");//V_PLAN_M8
			cs.setString(20, "");//V_PLAN_M9
			cs.setString(21, "");//V_PLAN_M10
			cs.setString(22, "");//V_PLAN_M11
			cs.setString(23, "");//V_PLAN_M12
			cs.setString(24, "");//V_PLAN_M_PRC
			cs.setString(25, "");//V_PLAN_S_PRC
			cs.setString(26, "");//V_ACT_M_PRC
			cs.setString(27, "");//V_ACT_S_PRC
			cs.setString(28, "");//V_NOT_CFM_DN
			cs.setString(29, "");//V_ITEM_GROUP_TYPE
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(31);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("QTY1", rs.getString("QTY1"));
				subObject.put("QTY2", rs.getString("QTY2"));
				subObject.put("QTY3", rs.getString("QTY3"));
				subObject.put("QTY4", rs.getString("QTY4"));
				subObject.put("QTY5", rs.getString("QTY5"));
				subObject.put("QTY6", rs.getString("QTY6"));
				subObject.put("QTY7", rs.getString("QTY7"));
				subObject.put("QTY8", rs.getString("QTY8"));
				subObject.put("QTY9", rs.getString("QTY9"));
				subObject.put("QTY10", rs.getString("QTY10"));
				subObject.put("QTY11", rs.getString("QTY11"));
				subObject.put("QTY12", rs.getString("QTY12"));
				subObject.put("QTY13", rs.getString("QTY13"));
				subObject.put("QTY14", rs.getString("QTY14"));
				subObject.put("QTY15", rs.getString("QTY15"));
				subObject.put("QTY16", rs.getString("QTY16"));
				subObject.put("QTY17", rs.getString("QTY17"));
				subObject.put("QTY18", rs.getString("QTY18"));
				subObject.put("QTY19", rs.getString("QTY19"));
				subObject.put("QTY20", rs.getString("QTY20"));
				subObject.put("QTY21", rs.getString("QTY21"));
				subObject.put("QTY22", rs.getString("QTY22"));
				subObject.put("QTY23", rs.getString("QTY23"));
				subObject.put("QTY24", rs.getString("QTY24"));
				subObject.put("QTY25", rs.getString("QTY25"));
				subObject.put("QTY26", rs.getString("QTY26"));
				subObject.put("QTY27", rs.getString("QTY27"));
				subObject.put("QTY28", rs.getString("QTY28"));
				subObject.put("QTY29", rs.getString("QTY29"));
				subObject.put("QTY30", rs.getString("QTY30"));
				subObject.put("QTY31", rs.getString("QTY31"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S2")) {
			cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PN_NO
			cs.setString(4, "");//V_PN_SEQ
			cs.setString(5, V_SEL_YYMM);//V_YYYY
			cs.setString(6, V_S_BP_CD);//V_S_BP_CD
			cs.setString(7, V_S_BP_NM);//V_S_BP_NM
			cs.setString(8, "");//V_M_BP_CD			
			cs.setString(9, "");//V_M_BP_NM			
			cs.setString(10, "");//V_ITEM_CD			
			cs.setString(11, "");//V_ITEM_NM			
			cs.setString(12, "");//V_PLAN_M1
			cs.setString(13, "");//V_PLAN_M2
			cs.setString(14, "");//V_PLAN_M3
			cs.setString(15, "");//V_PLAN_M4
			cs.setString(16, "");//V_PLAN_M5
			cs.setString(17, "");//V_PLAN_M6
			cs.setString(18, "");//V_PLAN_M7
			cs.setString(19, "");//V_PLAN_M8
			cs.setString(20, "");//V_PLAN_M9
			cs.setString(21, "");//V_PLAN_M10
			cs.setString(22, "");//V_PLAN_M11
			cs.setString(23, "");//V_PLAN_M12
			cs.setString(24, "");//V_PLAN_M_PRC
			cs.setString(25, "");//V_PLAN_S_PRC
			cs.setString(26, "");//V_ACT_M_PRC
			cs.setString(27, "");//V_ACT_S_PRC
			cs.setString(28, "");//V_NOT_CFM_DN
			cs.setString(29, "");//V_ITEM_GROUP_TYPE
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(31);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("PLAN_DN_AMT", rs.getString("PLAN_DN_AMT"));
				subObject.put("PLAN_DN_PF_AMT", rs.getString("PLAN_DN_PF_AMT"));
				subObject.put("PLAN_DN_PF_RATE", rs.getString("PLAN_DN_PF_RATE"));
				subObject.put("DN_AMT", rs.getString("DN_AMT"));
				subObject.put("DN_PF_AMT", rs.getString("DN_PF_AMT"));
				subObject.put("DN_PF_RATE", rs.getString("DN_PF_RATE"));
				subObject.put("DIF_DN_AMT", rs.getString("DIF_DN_AMT"));
				subObject.put("DIF_DN_PF_AMT", rs.getString("DIF_DN_PF_AMT"));
				subObject.put("DIF_DN_PF_RATE", rs.getString("DIF_DN_PF_RATE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S4")) {
			cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PN_NO
			cs.setString(4, "");//V_PN_SEQ
			cs.setString(5, V_SEL_YYMM);//V_YYYY
			cs.setString(6, "");//V_S_BP_CD
			cs.setString(7, "");//V_S_BP_NM
			cs.setString(8, "");//V_M_BP_CD			
			cs.setString(9, "");//V_M_BP_NM
			cs.setString(10, "");//V_ITEM_CD			
			cs.setString(11, "");//V_ITEM_NM			
			cs.setString(12, "");//V_PLAN_M1
			cs.setString(13, "");//V_PLAN_M2
			cs.setString(14, "");//V_PLAN_M3
			cs.setString(15, "");//V_PLAN_M4
			cs.setString(16, "");//V_PLAN_M5
			cs.setString(17, "");//V_PLAN_M6
			cs.setString(18, "");//V_PLAN_M7
			cs.setString(19, "");//V_PLAN_M8
			cs.setString(20, "");//V_PLAN_M9
			cs.setString(21, "");//V_PLAN_M10
			cs.setString(22, "");//V_PLAN_M11
			cs.setString(23, "");//V_PLAN_M12
			cs.setString(24, "");//V_PLAN_M_PRC
			cs.setString(25, "");//V_PLAN_S_PRC
			cs.setString(26, "");//V_ACT_M_PRC
			cs.setString(27, "");//V_ACT_S_PRC
			cs.setString(28, "");//V_NOT_CFM_DN
			cs.setString(29, "");//V_ITEM_GROUP_TYPE
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(31);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_GROUP_TYPE", rs.getString("ITEM_GROUP_TYPE"));
				subObject.put("PLAN_DN_AMT", rs.getString("PLAN_DN_AMT"));
				subObject.put("PLAN_DN_PF_AMT", rs.getString("PLAN_DN_PF_AMT"));
				subObject.put("PLAN_DN_PF_RATE", rs.getString("PLAN_DN_PF_RATE"));
				subObject.put("DN_AMT", rs.getString("DN_AMT"));
				subObject.put("DN_PF_AMT", rs.getString("DN_PF_AMT"));
				subObject.put("DN_PF_RATE", rs.getString("DN_PF_RATE"));
				subObject.put("DIF_DN_AMT", rs.getString("DIF_DN_AMT"));
				subObject.put("DIF_DN_PF_AMT", rs.getString("DIF_DN_PF_AMT"));
				subObject.put("DIF_DN_PF_RATE", rs.getString("DIF_DN_PF_RATE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S5")) {
			double plan_dn_amt1 = 0;
			double plan_pf_dn_amt1 = 0;
			double plan_pf_dn_rate1 = 0;
			double new_dn_amt1 = 0;
			double new_pf_dn_amt1 = 0;
			double new_pf_dn_rate1 = 0;
			double tot_dn_amt1 = 0;
			double tot_pf_dn_amt1 = 0;
			double tot_pf_dn_rate1 = 0;
			double dif_dn_amt1 = 0;
			double dif_pf_dn_amt1 = 0;
			double dif_pf_dn_rate1 = 0;
			
			double plan_dn_amt2 = 0;
			double plan_pf_dn_amt2 = 0;
			double plan_pf_dn_rate2 = 0;
			double new_dn_amt2 = 0;
			double new_pf_dn_amt2 = 0;
			double new_pf_dn_rate2 = 0;
			double tot_dn_amt2 = 0;
			double tot_pf_dn_amt2 = 0;
			double tot_pf_dn_rate2 = 0;
			double dif_dn_amt2 = 0;
			double dif_pf_dn_amt2 = 0;
			double dif_pf_dn_rate2 = 0;
			
			double plan_dn_amt3 = 0;
			double plan_pf_dn_amt3 = 0;
			double plan_pf_dn_rate3 = 0;
			double new_dn_amt3 = 0;
			double new_pf_dn_amt3 = 0;
			double new_pf_dn_rate3 = 0;
			double tot_dn_amt3 = 0;
			double tot_pf_dn_amt3 = 0;
			double tot_pf_dn_rate3 = 0;
			double dif_dn_amt3 = 0;
			double dif_pf_dn_amt3 = 0;
			double dif_pf_dn_rate3 = 0;
			
			cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_PN_NO
			cs.setString(4, "");//V_PN_SEQ
			cs.setString(5, V_S_TYPE.equals("YEAR") ? V_SEL_YY : V_SEL_YYMM);//V_YYYY
			cs.setString(6, "");//V_S_BP_CD
			cs.setString(7, "");//V_S_BP_NM
			cs.setString(8, "");//V_M_BP_CD			
			cs.setString(9, "");//V_M_BP_NM
			cs.setString(10, "");//V_ITEM_CD			
			cs.setString(11, "");//V_ITEM_NM			
			cs.setString(12, "");//V_PLAN_M1
			cs.setString(13, "");//V_PLAN_M2
			cs.setString(14, "");//V_PLAN_M3
			cs.setString(15, "");//V_PLAN_M4
			cs.setString(16, "");//V_PLAN_M5
			cs.setString(17, "");//V_PLAN_M6
			cs.setString(18, "");//V_PLAN_M7
			cs.setString(19, "");//V_PLAN_M8
			cs.setString(20, "");//V_PLAN_M9
			cs.setString(21, "");//V_PLAN_M10
			cs.setString(22, "");//V_PLAN_M11
			cs.setString(23, "");//V_PLAN_M12
			cs.setString(24, "");//V_PLAN_M_PRC
			cs.setString(25, "");//V_PLAN_S_PRC
			cs.setString(26, "");//V_ACT_M_PRC
			cs.setString(27, "");//V_ACT_S_PRC
			cs.setString(28, "");//V_NOT_CFM_DN
			cs.setString(29, "");//V_ITEM_GROUP_TYPE
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(31);
			while (rs.next()) {
				if (rs.getString("S_TYPE").equals("확정실적(사계)")) {
					plan_dn_amt1 = Double.parseDouble(rs.getString("PLAN_DN_AMT"));
					plan_pf_dn_amt1 = Double.parseDouble(rs.getString("PLAN_DN_PF_AMT"));
					plan_pf_dn_rate1 = Double.parseDouble(rs.getString("PLAN_DN_PF_RATE"));
					
					plan_dn_amt2 = Double.parseDouble(rs.getString("DN_AMT"));
					plan_pf_dn_amt2 = Double.parseDouble(rs.getString("DN_PF_AMT"));
					plan_pf_dn_rate2 = Double.parseDouble(rs.getString("DN_PF_RATE"));
					
					plan_dn_amt3 = Double.parseDouble(rs.getString("DIF_DN_AMT"));
					plan_pf_dn_amt3 = Double.parseDouble(rs.getString("DIF_DN_PF_AMT"));
					plan_pf_dn_rate3 = Double.parseDouble(rs.getString("DIF_DN_PF_RATE"));
				} else {
					tot_dn_amt2 = Double.parseDouble(rs.getString("DN_AMT"));
					tot_pf_dn_amt2 = Double.parseDouble(rs.getString("DN_PF_AMT"));
					tot_pf_dn_rate2 = Double.parseDouble(rs.getString("DN_PF_RATE"));
				}
				/* tot_dn_amt1 = plan_dn_amt1;
				tot_pf_dn_amt1 = plan_pf_dn_amt1;
				tot_pf_dn_rate1 = plan_pf_dn_rate1;
				
				new_dn_amt2 = tot_dn_amt2 - plan_dn_amt2;
				new_pf_dn_amt2 = tot_pf_dn_amt2 - plan_pf_dn_amt2;
				new_pf_dn_rate2 = tot_pf_dn_rate2 - plan_pf_dn_rate2;
				new_dn_amt3 = tot_dn_amt2 - plan_dn_amt2;
				new_pf_dn_amt3 = tot_pf_dn_amt2 - plan_pf_dn_amt2;
				new_pf_dn_rate3 = tot_pf_dn_rate2 - plan_pf_dn_rate2;
				
				dif_dn_amt2 = plan_dn_amt2 - plan_dn_amt1;
				dif_pf_dn_amt2 = plan_pf_dn_amt2 - plan_pf_dn_amt1;
				dif_pf_dn_rate2 = plan_pf_dn_rate2 - plan_pf_dn_rate1;
				dif_dn_amt3 = plan_dn_amt2 - plan_dn_amt1;
				dif_pf_dn_amt3 = plan_pf_dn_amt2 - plan_pf_dn_amt1;
				dif_pf_dn_rate3 = plan_pf_dn_rate2 - plan_pf_dn_rate1;
				
				tot_dn_amt3 = tot_dn_amt2 - tot_dn_amt1;
				tot_pf_dn_amt3 = tot_pf_dn_amt2 - tot_pf_dn_amt1;
				tot_pf_dn_rate3 = tot_pf_dn_rate2 - tot_pf_dn_rate1;
				
				subObject = new JSONObject();
				subObject.put("S_TYPE", rs.getString("S_TYPE"));
				subObject.put("PLAN_DN_AMT", rs.getString("PLAN_DN_AMT"));
				subObject.put("PLAN_DN_PF_AMT", rs.getString("PLAN_DN_PF_AMT"));
				subObject.put("PLAN_DN_PF_RATE", rs.getString("PLAN_DN_PF_RATE"));
				subObject.put("DN_AMT", rs.getString("DN_AMT"));
				subObject.put("DN_PF_AMT", rs.getString("DN_PF_AMT"));
				subObject.put("DN_PF_RATE", rs.getString("DN_PF_RATE"));
				subObject.put("DIF_DN_AMT", rs.getString("DIF_DN_AMT"));
				subObject.put("DIF_DN_PF_AMT", rs.getString("DIF_DN_PF_AMT"));
				subObject.put("DIF_DN_PF_RATE", rs.getString("DIF_DN_PF_RATE"));
				jsonArray.add(subObject); */
			}
			
			tot_dn_amt1 = plan_dn_amt1/1000000;
			tot_pf_dn_amt1 = plan_pf_dn_amt1/1000000;
			tot_pf_dn_rate1 = plan_pf_dn_rate1;
			
			new_dn_amt2 = (tot_dn_amt2 - plan_dn_amt2)/1000000;
			new_pf_dn_amt2 = (tot_pf_dn_amt2 - plan_pf_dn_amt2)/1000000;
			new_pf_dn_rate2 = tot_pf_dn_rate2 - plan_pf_dn_rate2;
			new_dn_amt3 = (tot_dn_amt2 - plan_dn_amt2)/1000000;
			new_pf_dn_amt3 = (tot_pf_dn_amt2 - plan_pf_dn_amt2)/1000000;
			new_pf_dn_rate3 = tot_pf_dn_rate2 - plan_pf_dn_rate2;
			
			//dif_dn_amt2 = (plan_dn_amt2 - plan_dn_amt1)/1000000;
			//dif_pf_dn_amt2 = (plan_pf_dn_amt2 - plan_pf_dn_amt1)/1000000;
			//dif_pf_dn_rate2 = plan_pf_dn_rate2 - plan_pf_dn_rate1;
			//dif_dn_amt3 = (plan_dn_amt2 - plan_dn_amt1)/1000000;
			//dif_pf_dn_amt3 = (plan_pf_dn_amt2 - plan_pf_dn_amt1)/1000000;
			//dif_pf_dn_rate3 = plan_pf_dn_rate2 - plan_pf_dn_rate1;
			
			tot_dn_amt3 = (tot_dn_amt2 - tot_dn_amt1)/1000000;
			tot_pf_dn_amt3 = (tot_pf_dn_amt2 - tot_pf_dn_amt1)/1000000;
			tot_pf_dn_rate3 = tot_pf_dn_rate2 - tot_pf_dn_rate1;
			
			plan_dn_amt1 = plan_dn_amt1/1000000;
			plan_pf_dn_amt1 = plan_pf_dn_amt1/1000000;
			
			plan_dn_amt2 = plan_dn_amt2/1000000;
			plan_pf_dn_amt2 = plan_pf_dn_amt2/1000000;
			
			plan_dn_amt3 = plan_dn_amt3/1000000;
			plan_pf_dn_amt3 = plan_pf_dn_amt3/1000000;
			
			tot_dn_amt2 = tot_dn_amt2/1000000;
			tot_pf_dn_amt2 = tot_pf_dn_amt2/1000000;
			
			subObject = new JSONObject();
			subObject.put("S_TYPE", "확정실적(사계)");
			subObject.put("PLAN_DN_AMT", Double.toString(plan_dn_amt1));
			subObject.put("PLAN_DN_PF_AMT", Double.toString(plan_pf_dn_amt1));
			subObject.put("PLAN_DN_PF_RATE", Double.toString(plan_pf_dn_rate1));
			subObject.put("DN_AMT", Double.toString(plan_dn_amt2));
			subObject.put("DN_PF_AMT", Double.toString(plan_pf_dn_amt2));
			subObject.put("DN_PF_RATE", Double.toString(plan_pf_dn_rate2));
			subObject.put("DIF_DN_AMT", Double.toString(plan_dn_amt3));
			subObject.put("DIF_DN_PF_AMT", Double.toString(plan_pf_dn_amt3));
			subObject.put("DIF_DN_PF_RATE", Double.toString(plan_pf_dn_rate3));
			jsonArray.add(subObject);
			
			subObject = new JSONObject();
			subObject.put("S_TYPE", "확정실적(신규)");
			subObject.put("PLAN_DN_AMT", Double.toString(new_dn_amt1));
			subObject.put("PLAN_DN_PF_AMT", Double.toString(new_pf_dn_amt1));
			subObject.put("PLAN_DN_PF_RATE", Double.toString(new_pf_dn_rate1));
			subObject.put("DN_AMT", Double.toString(new_dn_amt2));
			subObject.put("DN_PF_AMT", Double.toString(new_pf_dn_amt2));
			subObject.put("DN_PF_RATE", Double.toString(new_pf_dn_rate2));
			subObject.put("DIF_DN_AMT", Double.toString(new_dn_amt3));
			subObject.put("DIF_DN_PF_AMT", Double.toString(new_pf_dn_amt3));
			subObject.put("DIF_DN_PF_RATE", Double.toString(new_pf_dn_rate3));
			jsonArray.add(subObject);
			
			subObject = new JSONObject();
			subObject.put("S_TYPE", "확정실적(합계)");
			subObject.put("PLAN_DN_AMT", Double.toString(tot_dn_amt1));
			subObject.put("PLAN_DN_PF_AMT", Double.toString(tot_pf_dn_amt1));
			subObject.put("PLAN_DN_PF_RATE", Double.toString(tot_pf_dn_rate1));
			subObject.put("DN_AMT", Double.toString(tot_dn_amt2));
			subObject.put("DN_PF_AMT", Double.toString(tot_pf_dn_amt2));
			subObject.put("DN_PF_RATE", Double.toString(tot_pf_dn_rate2));
			subObject.put("DIF_DN_AMT", Double.toString(tot_dn_amt3));
			subObject.put("DIF_DN_PF_AMT", Double.toString(tot_pf_dn_amt3));
			subObject.put("DIF_DN_PF_RATE", Double.toString(tot_pf_dn_rate3));
			jsonArray.add(subObject);
			
			subObject = new JSONObject();
			subObject.put("S_TYPE", "예상 대비");
			subObject.put("PLAN_DN_AMT", Double.toString(dif_dn_amt1));
			subObject.put("PLAN_DN_PF_AMT", Double.toString(dif_pf_dn_amt1));
			subObject.put("PLAN_DN_PF_RATE", Double.toString(dif_pf_dn_rate1));
			subObject.put("DN_AMT", Double.toString(dif_dn_amt2));
			subObject.put("DN_PF_AMT", Double.toString(dif_pf_dn_amt2));
			subObject.put("DN_PF_RATE", Double.toString(dif_pf_dn_rate2));
			subObject.put("DIF_DN_AMT", Double.toString(dif_dn_amt3));
			subObject.put("DIF_DN_PF_AMT", Double.toString(dif_pf_dn_amt3));
			subObject.put("DIF_DN_PF_RATE", Double.toString(dif_pf_dn_rate3));
			jsonArray.add(subObject);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SBP")) {
			String sql = ""; 
			sql += " SELECT BP_NM S_BP_NM, BP_CD S_BP_CD "; 
			sql += " FROM B_BIZ_HSPF ";
			sql += " WHERE BIZ_TYPE IN ('C','T') ";
			//sql += " AND ORG_TYPE='O' ";
			sql += " AND COMP_ID = 'HSN' ";
			sql += " ORDER BY BP_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				jsonArray.add(subObject);
			}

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

		} /* else if (V_TYPE.equals("ITEM")) {
			String sql = ""; 
			sql += " SELECT B.ITEM_CD, B.ITEM_NM "; 
			sql += " FROM B_ITEM_SUPP_HSPF A ";
			sql += " LEFT OUTER JOIN B_ITEM_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.ITEM_CD = B.ITEM_CD ";
			sql += " WHERE BP_CD LIKE '%" + V_M_BP_CD + "%' "; 
			sql += " ORDER BY A.ITEM_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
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

		} */ else if(V_TYPE.equals("DEPT")){
			String sql = "";
			sql += " SELECT TRIM(DEPT_CD) DEPT_CD, TRIM(DEPT_NM) DEPT_NM FROM B_ACCT_DEPT@HSN_LINK ";
			sql += " WHERE DEPT_CD >= '1000' AND ORG_CHANGE_ID = (SELECT MAX(ORG_CHANGE_ID) FROM B_ACCT_DEPT@HSN_LINK) ORDER BY DEPT_CD ";
			
			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DEPT_CD", rs.getString("DEPT_CD"));
				subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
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

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					V_S_BP_NM = hashMap.get("S_BP_NM") == null ? "" : hashMap.get("S_BP_NM").toString();
					String V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String V_M_BP_NM = hashMap.get("M_BP_NM") == null ? "" : hashMap.get("M_BP_NM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					String V_PN_NO = hashMap.get("PN_NO") == null ? "" : hashMap.get("PN_NO").toString();
					String V_PN_SEQ = hashMap.get("PN_SEQ") == null ? "" : hashMap.get("PN_SEQ").toString();
					String V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					String V_PLAN_M1 = hashMap.get("PLAN_QTY") == null ? "" : hashMap.get("PLAN_QTY").toString();
					String V_ITEM_GROUP_TYPE = hashMap.get("ITEM_GROUP_TYPE") == null ? "" : hashMap.get("ITEM_GROUP_TYPE").toString();
					String V_BILL_PRC = hashMap.get("BILL_PRC") == null ? "" : hashMap.get("BILL_PRC").toString();
					String V_PLAN_S_PRC = hashMap.get("PLAN_S_PRC") == null ? "" : hashMap.get("PLAN_S_PRC").toString();
					String V_IV_PRC = hashMap.get("IV_PRC") == null ? "" : hashMap.get("IV_PRC").toString();
					String V_PLAN_M_PRC = hashMap.get("PLAN_M_PRC") == null ? "" : hashMap.get("PLAN_M_PRC").toString();

					cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_PN_NO);//V_PN_NO
					cs.setString(4, V_PN_SEQ);//V_PN_SEQ
					cs.setString(5, V_YYYYMM);//V_YYYYMM
					cs.setString(6, V_S_BP_CD);//V_S_BP_CD
					cs.setString(7, V_S_BP_NM);//V_S_BP_NM
					cs.setString(8, V_M_BP_CD);//V_M_BP_CD			
					cs.setString(9, V_M_BP_NM);//V_M_BP_NM			
					cs.setString(10, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(11, V_ITEM_NM);//V_ITEM_NM			
					cs.setString(12, V_PLAN_M1);//V_PLAN_M1
					cs.setString(13, "");//V_PLAN_M2
					cs.setString(14, "");//V_PLAN_M3
					cs.setString(15, "");//V_PLAN_M4
					cs.setString(16, "");//V_PLAN_M5
					cs.setString(17, "");//V_PLAN_M6
					cs.setString(18, "");//V_PLAN_M7
					cs.setString(19, "");//V_PLAN_M8
					cs.setString(20, "");//V_PLAN_M9
					cs.setString(21, "");//V_PLAN_M10
					cs.setString(22, "");//V_PLAN_M11
					cs.setString(23, "");//V_PLAN_M12
					cs.setString(24, V_PLAN_M_PRC);//V_PLAN_M_PRC
					cs.setString(25, V_PLAN_S_PRC);//V_PLAN_S_PRC
					cs.setString(26, V_IV_PRC);//V_ACT_M_PRC
					cs.setString(27, V_BILL_PRC);//V_ACT_S_PRC
					cs.setString(28, "");//V_NOT_CFM_DN
					cs.setString(29, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
					cs.setString(30, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				V_S_BP_NM = jsondata.get("S_BP_NM") == null ? "" : jsondata.get("S_BP_NM").toString();
				String V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String V_M_BP_NM = jsondata.get("M_BP_NM") == null ? "" : jsondata.get("M_BP_NM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				String V_PN_NO = jsondata.get("PN_NO") == null ? "" : jsondata.get("PN_NO").toString();
				String V_PN_SEQ = jsondata.get("PN_SEQ") == null ? "" : jsondata.get("PN_SEQ").toString();
				String V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				String V_PLAN_M1 = jsondata.get("PLAN_QTY") == null ? "" : jsondata.get("PLAN_QTY").toString();
				String V_ITEM_GROUP_TYPE = jsondata.get("ITEM_GROUP_TYPE") == null ? "" : jsondata.get("ITEM_GROUP_TYPE").toString();
				String V_BILL_PRC = jsondata.get("BILL_PRC") == null ? "" : jsondata.get("BILL_PRC").toString();
				String V_PLAN_S_PRC = jsondata.get("PLAN_S_PRC") == null ? "" : jsondata.get("PLAN_S_PRC").toString();
				String V_IV_PRC = jsondata.get("IV_PRC") == null ? "" : jsondata.get("IV_PRC").toString();
				String V_PLAN_M_PRC = jsondata.get("PLAN_M_PRC") == null ? "" : jsondata.get("PLAN_M_PRC").toString();

				cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_PN_NO);//V_PN_NO
				cs.setString(4, V_PN_SEQ);//V_PN_SEQ
				cs.setString(5, V_YYYYMM);//V_YYYYMM
				cs.setString(6, V_S_BP_CD);//V_S_BP_CD
				cs.setString(7, V_S_BP_NM);//V_S_BP_NM
				cs.setString(8, V_M_BP_CD);//V_M_BP_CD			
				cs.setString(9, V_M_BP_NM);//V_M_BP_NM			
				cs.setString(10, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(11, V_ITEM_NM);//V_ITEM_NM			
				cs.setString(12, V_PLAN_M1);//V_PLAN_M1
				cs.setString(13, "");//V_PLAN_M2
				cs.setString(14, "");//V_PLAN_M3
				cs.setString(15, "");//V_PLAN_M4
				cs.setString(16, "");//V_PLAN_M5
				cs.setString(17, "");//V_PLAN_M6
				cs.setString(18, "");//V_PLAN_M7
				cs.setString(19, "");//V_PLAN_M8
				cs.setString(20, "");//V_PLAN_M9
				cs.setString(21, "");//V_PLAN_M10
				cs.setString(22, "");//V_PLAN_M11
				cs.setString(23, "");//V_PLAN_M12
				cs.setString(24, V_PLAN_M_PRC);//V_PLAN_M_PRC
				cs.setString(25, V_PLAN_S_PRC);//V_PLAN_S_PRC
				cs.setString(26, V_IV_PRC);//V_ACT_M_PRC
				cs.setString(27, V_BILL_PRC);//V_ACT_S_PRC
				cs.setString(28, "");//V_NOT_CFM_DN
				cs.setString(29, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
				cs.setString(30, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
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
	}
%>


