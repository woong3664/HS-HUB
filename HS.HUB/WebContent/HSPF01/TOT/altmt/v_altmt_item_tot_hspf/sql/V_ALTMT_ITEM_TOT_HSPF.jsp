<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="org.json.simple.parser.JSONParser"%>
<%@page import="org.json.simple.parser.ParseException"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.text.DateFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.util.Date"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@ page import="java.util.Enumeration"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONArray jsonArray2 = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_BS_YEAR = request.getParameter("V_YEAR") == null ? "" : request.getParameter("V_YEAR").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_TEMP = request.getParameter("V_TEMP") == null ? "" : request.getParameter("V_TEMP").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").toUpperCase();
		String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").toUpperCase();
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").toUpperCase();

		String ip = null;
        ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("Proxy-Client-IP"); 
        } 
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("WL-Proxy-Client-IP"); 
        } 
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("HTTP_CLIENT_IP"); 
        } 
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("HTTP_X_FORWARDED_FOR"); 
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("X-Real-IP"); 
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("X-RealIP"); 
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("REMOTE_ADDR");
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getRemoteAddr(); 
        }
        
        
        String jsonParams = "";
        
        Enumeration params = request.getParameterNames();
     	while (params.hasMoreElements()){
     	    String name = (String)params.nextElement();
     	   jsonParams += name + "=" + request.getParameter(name) + "&";
     	}
     	
		if(jsonParams.length() > 450) 
			jsonParams = jsonParams.substring(0,450);
     	
     	cs = conn.prepareCall("call USP_Z_LOG_INS(?,?,?,?,?,?)");
     	cs.setString(1, V_COMP_ID); //V_COMP_ID 			
		cs.setString(2, V_TYPE); //V_TYPE 				
		cs.setString(3, ip); // 			
		cs.setString(4, jsonParams); // 			
		cs.setString(5, V_USR_ID); // 			
		cs.setString(6, "V_ALTMT_ITEM_TOT_HSPF"); // 	
		cs.executeQuery();


		if(V_TYPE.equals("S_M_1")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_M_2")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("VAL", rs.getString("VAL"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_M_3")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("APPROV_DT", rs.getString("APPROV_DT"));
				subObject.put("REQ_DEPT_NM", rs.getString("REQ_DEPT_NM"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				subObject.put("FR_USE_QTY1", rs.getString("FR_USE_QTY1"));
				subObject.put("QC_REASON", rs.getString("QC_REASON"));
				
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if (V_TYPE.equals("S_P1_1")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P1_2")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("IND_TYPE", rs.getString("IND_TYPE"));
				subObject.put("START_DT", rs.getString("START_DT"));
				subObject.put("REG_NM", rs.getString("REG_NM"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				subObject.put("TRANS_TYPE", rs.getString("TRANS_TYPE"));
				subObject.put("ADDRESS", rs.getString("ADDRESS"));
				subObject.put("FACTORY_ADDR", rs.getString("FACTORY_ADDR"));
				subObject.put("IND_CLASS", rs.getString("IND_CLASS"));
				subObject.put("BP_URL", rs.getString("BP_URL"));
				subObject.put("USR", rs.getString("USR"));
				subObject.put("TEL_NO", rs.getString("TEL_NO"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P1_3")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("CGP_RK", rs.getString("CGP_RK"));
				subObject.put("CGP_TK", rs.getString("CGP_TK"));
				subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
				subObject.put("ADDRESS", rs.getString("ADDRESS"));
				subObject.put("TEL_NO", rs.getString("TEL_NO"));
				subObject.put("FAX_NO", rs.getString("FAX_NO"));
				subObject.put("HAND_TEL", rs.getString("HAND_TEL"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P1_4")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("QTY", rs.getString("QTY"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P1_5")) {
			//cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			//cs.setString(1, V_COMP_ID);
			//cs.setString(2, V_TYPE);
			//cs.setString(3, V_ITEM_CD);
			//cs.setString(4, V_TEMP);
			//cs.setString(5, V_BP_NM);
			//cs.setString(6, V_BP_CD);
			//cs.setString(7, V_YYYYMM);
			//cs.setString(8, V_FROM_DT);
			//cs.setString(9, V_TO_DT);
			//cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			//cs.executeQuery();
			//rs = (ResultSet) cs.getObject(10);
			//while (rs.next()) {
			//	subObject = new JSONObject();
			//	subObject.put("Y3", "4768"); //18년
			//	subObject.put("Y2", "3906"); //19년
			//	subObject.put("Y1", "3280"); //20년
			//	subObject.put("Y0", "6315"); //21년
			//	jsonArray.add(subObject);
			//}
			if(V_BP_CD.equals("03574")) {
				subObject = new JSONObject();
				subObject.put("Y3", "4768"); //18년
				subObject.put("Y2", "3906"); //19년
				subObject.put("Y1", "3280"); //20년
				subObject.put("Y0", "6315"); //21년
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} 
		
		else if(V_TYPE.equals("S_P2_1")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				subObject.put("ORIGIN_NM", rs.getString("ORIGIN_NM"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ITEM_TYPE1", rs.getString("ITEM_TYPE1"));
				subObject.put("ITEM_TYPE2", rs.getString("ITEM_TYPE2"));
				subObject.put("SS", rs.getString("SS"));
				subObject.put("HS_CD", rs.getString("HS_CD"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P2_2")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("DOC_SEQ", rs.getString("DOC_SEQ"));
				subObject.put("FILE_NM", rs.getString("FILE_NM"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("INSRT_DT", rs.getString("INSRT_DT"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P3_1")) {
			V_FROM_DT = V_FROM_DT == "" ? "" : request.getParameter("V_FROM_DT").toUpperCase().substring(0,10);
			V_TO_DT = V_TO_DT == "" ? "" : request.getParameter("V_TO_DT").toUpperCase().substring(0,10);

			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID", rs.getString("COMP_ID"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));

				subObject.put("BF_3_01", rs.getString("BF_3_01"));	
				subObject.put("BF_3_02", rs.getString("BF_3_02"));
				subObject.put("BF_3_03", rs.getString("BF_3_03"));
				subObject.put("BF_3_04", rs.getString("BF_3_04"));
				subObject.put("BF_3_05", rs.getString("BF_3_05"));
				subObject.put("BF_3_06", rs.getString("BF_3_06"));
				subObject.put("BF_3_07", rs.getString("BF_3_07"));
				subObject.put("BF_3_08", rs.getString("BF_3_08"));
				subObject.put("BF_3_09", rs.getString("BF_3_09"));
				subObject.put("BF_3_10", rs.getString("BF_3_10"));
				subObject.put("BF_3_11", rs.getString("BF_3_11"));
				subObject.put("BF_3_12", rs.getString("BF_3_12"));
				
				subObject.put("BF_2_01", rs.getString("BF_2_01"));
				subObject.put("BF_2_02", rs.getString("BF_2_02"));
				subObject.put("BF_2_03", rs.getString("BF_2_03"));
				subObject.put("BF_2_04", rs.getString("BF_2_04"));
				subObject.put("BF_2_05", rs.getString("BF_2_05"));
				subObject.put("BF_2_06", rs.getString("BF_2_06"));
				subObject.put("BF_2_07", rs.getString("BF_2_07"));
				subObject.put("BF_2_08", rs.getString("BF_2_08"));
				subObject.put("BF_2_09", rs.getString("BF_2_09"));
				subObject.put("BF_2_10", rs.getString("BF_2_10"));
				subObject.put("BF_2_11", rs.getString("BF_2_11"));
				subObject.put("BF_2_12", rs.getString("BF_2_12"));

				subObject.put("BF_1_01", rs.getString("BF_1_01"));
				subObject.put("BF_1_02", rs.getString("BF_1_02"));
				subObject.put("BF_1_03", rs.getString("BF_1_03"));
				subObject.put("BF_1_04", rs.getString("BF_1_04"));
				subObject.put("BF_1_05", rs.getString("BF_1_05"));
				subObject.put("BF_1_06", rs.getString("BF_1_06"));
				subObject.put("BF_1_07", rs.getString("BF_1_07"));
				subObject.put("BF_1_08", rs.getString("BF_1_08"));
				subObject.put("BF_1_09", rs.getString("BF_1_09"));
				subObject.put("BF_1_10", rs.getString("BF_1_10"));
				subObject.put("BF_1_11", rs.getString("BF_1_11"));
				subObject.put("BF_1_12", rs.getString("BF_1_12"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("S_P3_2")) {
			V_FROM_DT = V_FROM_DT == "" ? "" : request.getParameter("V_FROM_DT").toUpperCase().substring(0,10);
			V_TO_DT = V_TO_DT == "" ? "" : request.getParameter("V_TO_DT").toUpperCase().substring(0,10);

			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			int V_SUM = 0;
			int V_CNT = 0;
			int V_AVG = 0;
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("SOJE_QTY", rs.getString("SOJE_QTY"));
				V_CNT ++;
				V_SUM += Integer.parseInt(rs.getString("AVG_QTY"));
				jsonArray.add(subObject);
			}
			//평균
			if(V_SUM > 0 && V_CNT > 0) {
				V_AVG = V_SUM/V_CNT;
			}
			
			subObject = new JSONObject();
			for (int i = 0; i < jsonArray.size(); i++){
				subObject = (JSONObject) jsonArray.get(i);
				subObject.put("AVG_QTY", V_AVG);
				jsonArray2.add(subObject);
			}
			
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray2);
		} else if(V_TYPE.equals("S_P31_1")) {
			V_FROM_DT = V_FROM_DT == "" ? "" : request.getParameter("V_FROM_DT").toUpperCase().substring(0,10);
			V_TO_DT = V_TO_DT == "" ? "" : request.getParameter("V_TO_DT").toUpperCase().substring(0,10);

			V_TYPE = "S_P3_2";
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, V_TEMP);
			cs.setString(5, V_BP_NM);
			cs.setString(6, V_BP_CD);
			cs.setString(7, V_YYYYMM);
			cs.setString(8, V_FROM_DT);
			cs.setString(9, V_TO_DT);
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			int V_SUM = 0;
			int V_CNT = 0;
			int V_AVG = 0;

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("SOJE_QTY", rs.getString("SOJE_QTY"));
				subObject.put("HSTN_QTY", rs.getString("HSTN_QTY"));
				subObject.put("HSNI_QTY", rs.getString("HSNI_QTY"));
				subObject.put("OTHER_QTY", rs.getString("OTHER_QTY"));
				V_CNT ++;
				V_SUM += Integer.parseInt(rs.getString("AVG_QTY"));
				jsonArray.add(subObject);
			}
			//평균
			if(V_SUM > 0 && V_CNT > 0) {
				V_AVG = V_SUM/V_CNT;
			}
			
			subObject = new JSONObject();
			for (int i = 0; i < jsonArray.size(); i++){
				subObject = (JSONObject) jsonArray.get(i);
				subObject.put("AVG_QTY", V_AVG);
				jsonArray2.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray2);
		} else if(V_TYPE.equals("S_P4_1")) {
			cs = conn.prepareCall("call USP_003_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			V_TYPE = "S";
			callProcedure(cs, V_TYPE, "", "", V_ITEM_CD, "", "", "", "", "", "", "", "", "", "", "", "");
			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DOC_NO", rs.getString("DOC_NO"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				subObject.put("ORIGIN_CD", rs.getString("ORIGIN_CD"));
				subObject.put("SUMMARY", rs.getString("SUMMARY"));
				subObject.put("USE_YN", rs.getString("USE_YN"));
				subObject.put("YS_YN", rs.getString("YS_YN"));
				subObject.put("REQ_DEPT_NM", rs.getString("REQ_DEPT_NM"));
				subObject.put("QC_REASON", rs.getString("QC_REASON"));
				subObject.put("APPROV_DT", rs.getString("APPROV_DT"));
				subObject.put("REPORT", rs.getString("REPORT"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("P4_SYNC")) {
			
			String V_USR_NM = request.getParameter("V_USR_NM") == null ? "" : request.getParameter("V_USR_NM").toUpperCase();
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			if (jsonData.lastIndexOf("},{") > 0) {
				JSONArray jsonDt = (JSONArray) JSONValue.parse(jsonData);
				if(jsonDt.size() > 0) {
					for (int i = 0; i < jsonDt.size(); i++) {
						HashMap hashMap = (HashMap) jsonDt.get(i);
						
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						String V_DOC_NO = hashMap.get("DOC_NO") == null ? "" : hashMap.get("DOC_NO").toString();
						String V_MAKER = hashMap.get("MAKER") == null ? "" : hashMap.get("MAKER").toString();
						String V_CHG_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
						String V_CHG_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
						String V_ORIGIN = hashMap.get("ORIGIN_CD") == null ? "" : hashMap.get("ORIGIN_CD").toString();
						String V_SUMMARY = hashMap.get("SUMMARY") == null ? "" : hashMap.get("SUMMARY").toString();
						String V_USE_YN = hashMap.get("USE_YN") == null ? "" : hashMap.get("USE_YN").toString();
						String V_YS_YN = hashMap.get("YS_YN") == null ? "" : hashMap.get("YS_YN").toString();
						String V_REQ_DEPT_NM = hashMap.get("REQ_DEPT_NM") == null ? "" : hashMap.get("REQ_DEPT_NM").toString();
						String V_QC_REASON = hashMap.get("QC_REASON") == null ? "" : hashMap.get("QC_REASON").toString();
						String V_APPROV_DT = hashMap.get("APPROV_DT") == null ? "" : hashMap.get("APPROV_DT").toString().substring(0,10);

						cs = conn.prepareCall("call USP_003_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						callProcedure(cs, V_TYPE, V_DOC_NO, V_MAKER, V_ITEM_CD, V_ITEM_NM, V_CHG_ITEM_CD, V_CHG_ITEM_NM, V_ORIGIN, V_SUMMARY, V_USE_YN, V_YS_YN, V_REQ_DEPT_NM, V_QC_REASON, V_APPROV_DT, V_USR_ID, V_USR_NM);
					}
				}
			} else {
				JSONObject jsonDt = JSONObject.fromObject(jsonData);

				V_TYPE = jsonDt.get("V_TYPE") == null ? "" : jsonDt.get("V_TYPE").toString();
				String V_DOC_NO = jsonDt.get("DOC_NO") == null ? "" : jsonDt.get("DOC_NO").toString();
				String V_MAKER = jsonDt.get("MAKER") == null ? "" : jsonDt.get("MAKER").toString();
				String V_CHG_ITEM_CD = jsonDt.get("ITEM_CD") == null ? "" : jsonDt.get("ITEM_CD").toString();
				String V_CHG_ITEM_NM = jsonDt.get("ITEM_NM") == null ? "" : jsonDt.get("ITEM_NM").toString();
				String V_ORIGIN = jsonDt.get("ORIGIN_CD") == null ? "" : jsonDt.get("ORIGIN_CD").toString();
				String V_SUMMARY = jsonDt.get("SUMMARY") == null ? "" : jsonDt.get("SUMMARY").toString();
				String V_USE_YN = jsonDt.get("USE_YN") == null ? "" : jsonDt.get("USE_YN").toString();
				String V_YS_YN = jsonDt.get("YS_YN") == null ? "" : jsonDt.get("YS_YN").toString();
				String V_REQ_DEPT_NM = jsonDt.get("REQ_DEPT_NM") == null ? "" : jsonDt.get("REQ_DEPT_NM").toString();
				String V_QC_REASON = jsonDt.get("QC_REASON") == null ? "" : jsonDt.get("QC_REASON").toString();
				String V_APPROV_DT = jsonDt.get("APPROV_DT") == null ? "" : jsonDt.get("APPROV_DT").toString().substring(0,10);
				
				cs = conn.prepareCall("call USP_003_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				callProcedure(cs, V_TYPE, V_DOC_NO, V_MAKER, V_ITEM_CD, V_ITEM_NM, V_CHG_ITEM_CD, V_CHG_ITEM_NM, V_ORIGIN, V_SUMMARY, V_USE_YN, V_YS_YN, V_REQ_DEPT_NM, V_QC_REASON, V_APPROV_DT, V_USR_ID, V_USR_NM);
			}
			
			jsonObject.put("success", true);
		} else if(V_TYPE.equals("S_P5_1")) {
			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_ITEM_CD);
			cs.setString(4, "");
			cs.setString(5, "");
			cs.setString(6, "");
			cs.setString(7, "");
			cs.setString(8, "");
			cs.setString(9, "");
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("OCCUR_COMP_ID", rs.getString("OCCUR_COMP_ID"));
				//subObject.put("COMP_NM", rs.getString("COMP_NM"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("BAD_TEXT", rs.getString("BAD_TEXT"));
				subObject.put("BAD_REASON", rs.getString("BAD_REASON"));
				subObject.put("MIX_NM", rs.getString("MIX_NM"));
				subObject.put("BAD_WEIGHT", rs.getString("BAD_WEIGHT"));
				subObject.put("OCCUR_LOT", rs.getString("OCCUR_LOT"));
				subObject.put("CLAIM_AMT", rs.getString("CLAIM_AMT"));
				subObject.put("REPORT", rs.getString("REPORT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("SEQ", rs.getString("SEQ"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
		} else if(V_TYPE.equals("P5_SYNC")) {
			
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			if (jsonData.lastIndexOf("},{") > 0) {
				JSONArray jsonDt = (JSONArray) JSONValue.parse(jsonData);
				if(jsonDt.size() > 0) {
					for (int i = 0; i < jsonDt.size(); i++) {
						HashMap hashMap = (HashMap) jsonDt.get(i);
						//V_ITEM_CD은 상단에있음
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString().substring(0,7);
						String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
						String V_OCCUR_COMP_ID = hashMap.get("OCCUR_COMP_ID") == null ? "" : hashMap.get("OCCUR_COMP_ID").toString();
						String V_S_BP_NM = hashMap.get("S_BP_NM") == null ? "" : hashMap.get("S_BP_NM").toString();
						String V_MAKER = hashMap.get("MAKER") == null ? "" : hashMap.get("MAKER").toString();
						String V_BAD_TEXT = hashMap.get("BAD_TEXT") == null ? "" : hashMap.get("BAD_TEXT").toString();
						String V_BAD_REASON = hashMap.get("BAD_REASON") == null ? "" : hashMap.get("BAD_REASON").toString();
						String V_MIX_NM = hashMap.get("MIX_NM") == null ? "" : hashMap.get("MIX_NM").toString();
						String V_BAD_WEIGHT = hashMap.get("BAD_WEIGHT") == null ? "" : hashMap.get("BAD_WEIGHT").toString();
						String V_OCCUR_LOT = hashMap.get("OCCUR_LOT") == null ? "" : hashMap.get("OCCUR_LOT").toString();
						String V_CLAIM_AMT = hashMap.get("CLAIM_AMT") == null ? "" : hashMap.get("CLAIM_AMT").toString();

						cs = conn.prepareCall("call USP_003_V_ALTMT_ITEM_TOT_HSPF2(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						callProcedure2(cs, V_COMP_ID,V_TYPE,V_YYYYMM,V_ITEM_CD,V_SEQ,V_OCCUR_COMP_ID,V_S_BP_NM,V_MAKER,V_BAD_TEXT,V_BAD_REASON,V_MIX_NM,V_BAD_WEIGHT,V_OCCUR_LOT,V_CLAIM_AMT,V_USR_ID);
					}
				}
			} else {
				JSONObject jsonDt = JSONObject.fromObject(jsonData);
				//V_ITEM_CD은 상단에있음
				V_TYPE = jsonDt.get("V_TYPE") == null ? "" : jsonDt.get("V_TYPE").toString();
				V_YYYYMM = jsonDt.get("YYYYMM") == null ? "" : jsonDt.get("YYYYMM").toString().substring(0,7);
				String V_SEQ = jsonDt.get("SEQ") == null ? "" : jsonDt.get("SEQ").toString();
				String V_OCCUR_COMP_ID = jsonDt.get("OCCUR_COMP_ID") == null ? "" : jsonDt.get("OCCUR_COMP_ID").toString();
				String V_S_BP_NM = jsonDt.get("S_BP_NM") == null ? "" : jsonDt.get("S_BP_NM").toString();
				String V_MAKER = jsonDt.get("MAKER") == null ? "" : jsonDt.get("MAKER").toString();
				String V_BAD_TEXT = jsonDt.get("BAD_TEXT") == null ? "" : jsonDt.get("BAD_TEXT").toString();
				String V_BAD_REASON = jsonDt.get("BAD_REASON") == null ? "" : jsonDt.get("BAD_REASON").toString();
				String V_MIX_NM = jsonDt.get("MIX_NM") == null ? "" : jsonDt.get("MIX_NM").toString();
				String V_BAD_WEIGHT = jsonDt.get("BAD_WEIGHT") == null ? "" : jsonDt.get("BAD_WEIGHT").toString();
				String V_OCCUR_LOT = jsonDt.get("OCCUR_LOT") == null ? "" : jsonDt.get("OCCUR_LOT").toString();
				String V_CLAIM_AMT = jsonDt.get("CLAIM_AMT") == null ? "" : jsonDt.get("CLAIM_AMT").toString();
				
				cs = conn.prepareCall("call USP_003_V_ALTMT_ITEM_TOT_HSPF2(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				callProcedure2(cs, V_COMP_ID,V_TYPE,V_YYYYMM,V_ITEM_CD,V_SEQ,V_OCCUR_COMP_ID,V_S_BP_NM,V_MAKER,V_BAD_TEXT,V_BAD_REASON,V_MIX_NM,V_BAD_WEIGHT,V_OCCUR_LOT,V_CLAIM_AMT,V_USR_ID);
			}
			
			jsonObject.put("success", true);
		}

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
			//cs = conn.prepareCall("call USP_V_ALTMT_ITEM_MST(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			//cs.setString(1, V_COMP_ID); //V_COMP_ID 			
			//cs.setString(2, V_TYPE); //V_TYPE 				
			//cs.setString(3, V_BS_YEAR); //V_BS_YEAR 			
			//cs.setString(4, V_ITEM_CD); //V_ITEM_CD 			
			//cs.setString(5, ""); //V_ITEM_NM 			
			//cs.setString(6, ""); //V_GROUP_TYPE_CD 	
			//cs.setString(7, ""); //V_IV_TYPE 			
			//cs.setString(8, ""); //V_M_BP_CD			
			//cs.setString(9, ""); //V_MAKER 			
			//cs.setString(10, ""); //V_ORIGIN 			
			//cs.setString(11, ""); //V_REGION_FT 		
			//cs.setString(12, ""); //V_CAPA_MT_YR 		
			//cs.setString(13, ""); //V_OLD_ITEM_CD 		
			//cs.setString(14, ""); //V_HSM_ITEM_CD 		
			//cs.setString(15, ""); //V_GRADE 			
			//cs.setString(16, ""); //V_MNTH_USE 			
			//cs.setString(17, ""); //V_SL_PER 			
			//cs.setString(18, ""); //V_FL_PER 			
			//cs.setString(19, ""); //V_MAT_DEV_PER 		
			//cs.setString(20, ""); //V_TPE_PER 			
			//cs.setString(21, ""); //V_EXWILL_PER 		
			//cs.setString(22, ""); //V_APPLY_ITEM_CD
			//cs.setString(23, V_USR_ID); //V_USR_ID 	
			//cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
			//cs.executeQuery();
			//
			//rs = (ResultSet) cs.getObject(24);
			//while (rs.next()) {
			//	subObject = new JSONObject();
			//	subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
			//	subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
			//	subObject.put("GROUP_TYPE_CD", rs.getString("GROUP_TYPE_CD"));
			//	subObject.put("GROUP_TYPE_NM", rs.getString("GROUP_TYPE_NM"));
			//	subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
			//	subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
			//	subObject.put("BP_NM", rs.getString("BP_NM"));
			//	subObject.put("MAKER", rs.getString("MAKER"));
			//	subObject.put("ORIGIN", rs.getString("ORIGIN"));
			//	subObject.put("REGION_FT", rs.getString("REGION_FT"));
			//	subObject.put("CAPA_MT_YR", rs.getString("CAPA_MT_YR"));
			//	subObject.put("OLD_ITEM_CD", rs.getString("OLD_ITEM_CD"));
			//	subObject.put("HSM_ITEM_CD", rs.getString("HSM_ITEM_CD"));
			//	subObject.put("GRADE", rs.getString("GRADE"));
			//	subObject.put("MNTH_USE", rs.getString("MNTH_USE"));
			//	subObject.put("SL_PER", rs.getString("SL_PER"));
			//	subObject.put("FL_PER", rs.getString("FL_PER"));
			//	subObject.put("MAT_DEV_PER", rs.getString("MAT_DEV_PER"));
			//	subObject.put("TPE_PER", rs.getString("TPE_PER"));
			//	subObject.put("EXWILL_PER", rs.getString("EXWILL_PER"));
			//	subObject.put("APPLY_ITEM_CD", rs.getString("APPLY_ITEM_CD"));
			//	subObject.put("REG_NM", rs.getString("REG_NM"));
			//	subObject.put("MIX_ROLL", rs.getString("MIX_ROLL"));
			//	subObject.put("FINAL_ITEM", rs.getString("FINAL_ITEM"));
			//	subObject.put("HQ_LOCATION", rs.getString("HQ_LOCATION"));
			//	subObject.put("FACTORY_LOCATION", rs.getString("FACTORY_LOCATION"));
			//	subObject.put("AMOUNT", rs.getString("AMOUNT"));
			//	jsonArray.add(subObject);
			//}
			//jsonObject.put("resultList", jsonArray);
			//response.setContentType("text/plain; charset=UTF-8");
			//PrintWriter pw = response.getWriter();
			//pw.print(jsonObject);
			//pw.flush();
			//pw.close();

// 		} else if (V_TYPE.equals("T")) {
// 			cs = conn.prepareCall("call USP_V_ALTMT_ITEM_MST(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
// 			cs.setString(1, V_COMP_ID); //V_COMP_ID 			
// 			cs.setString(2, V_TYPE); //V_TYPE 				
// 			cs.setString(3, V_BS_YEAR); //V_BS_YEAR 			
// 			cs.setString(4, V_ITEM_CD); //V_ITEM_CD 			
// 			cs.setString(5, ""); //V_ITEM_NM 			
// 			cs.setString(6, ""); //V_GROUP_TYPE_CD 	
// 			cs.setString(7, ""); //V_IV_TYPE 			
// 			cs.setString(8, ""); //V_M_BP_CD			
// 			cs.setString(9, ""); //V_MAKER 			
// 			cs.setString(10, ""); //V_ORIGIN 			
// 			cs.setString(11, ""); //V_REGION_FT 		
// 			cs.setString(12, ""); //V_CAPA_MT_YR 		
// 			cs.setString(13, ""); //V_OLD_ITEM_CD 		
// 			cs.setString(14, ""); //V_HSM_ITEM_CD 		
// 			cs.setString(15, ""); //V_GRADE 			
// 			cs.setString(16, ""); //V_MNTH_USE 			
// 			cs.setString(17, ""); //V_SL_PER 			
// 			cs.setString(18, ""); //V_FL_PER 			
// 			cs.setString(19, ""); //V_MAT_DEV_PER 		
// 			cs.setString(20, ""); //V_TPE_PER 			
// 			cs.setString(21, ""); //V_EXWILL_PER 		
// 			cs.setString(22, ""); //V_APPLY_ITEM_CD
// 			cs.setString(23, V_USR_ID); //V_USR_ID 	
// 			cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
// 			cs.executeQuery();
			
// 		} else if (V_TYPE.equals("SYNC")) {
// 			request.setCharacterEncoding("utf-8");
// 			String[] findList = { "#", "+", "&", "%", " " };
// 			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

// 			String data = request.getParameter("data");
// 			data = StringUtils.replaceEach(data, findList, replList);
// 			String jsonData = URLDecoder.decode(data, "UTF-8");

// 			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
// 				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

// 				for (int i = 0; i < jsonAr.size(); i++) {
// 					HashMap hashMap = (HashMap) jsonAr.get(i);
// 					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
// 					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
// 					String V_HSM_ITEM_CD = hashMap.get("HSM_ITEM_CD") == null ? "" : hashMap.get("HSM_ITEM_CD").toString();
// 					String V_OLD_ITEM_CD = hashMap.get("OLD_ITEM_CD") == null ? "" : hashMap.get("OLD_ITEM_CD").toString();
// 					String V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
// 					String V_GROUP_TYPE_CD = hashMap.get("GROUP_TYPE_CD") == null ? "" : hashMap.get("GROUP_TYPE_CD").toString();
// 					String V_GRADE = hashMap.get("GRADE") == null ? "" : hashMap.get("GRADE").toString();
// 					String V_IV_TYPE = hashMap.get("IV_TYPE") == null ? "" : hashMap.get("IV_TYPE").toString();
// 					String V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
// 					String V_MAKER = hashMap.get("MAKER") == null ? "" : hashMap.get("MAKER").toString();
// 					String V_ORIGIN = hashMap.get("ORIGIN") == null ? "" : hashMap.get("ORIGIN").toString();
// 					String V_REGION_FT = hashMap.get("REGION_FT") == null ? "" : hashMap.get("REGION_FT").toString();
// 					String V_CAPA_MT_YR = hashMap.get("CAPA_MT_YR") == null ? "" : hashMap.get("CAPA_MT_YR").toString();
// 					String V_MNTH_USE = hashMap.get("MNTH_USE") == null ? "" : hashMap.get("MNTH_USE").toString();
					
// 					String V_SL_PER = hashMap.get("SL_PER") == null ? "" : hashMap.get("SL_PER").toString();
// 					String V_FL_PER = hashMap.get("FL_PER") == null ? "" : hashMap.get("FL_PER").toString();
// 					String V_MAT_DEV_PER = hashMap.get("MAT_DEV_PER") == null ? "" : hashMap.get("MAT_DEV_PER").toString();
// 					String V_TPE_PER = hashMap.get("TPE_PER") == null ? "" : hashMap.get("TPE_PER").toString();
// 					String V_EXWILL_PER = hashMap.get("EXWILL_PER") == null ? "" : hashMap.get("EXWILL_PER").toString();

// 					cs = conn.prepareCall("call USP_V_ALTMT_ITEM_MST(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
// 					cs.setString(1, V_COMP_ID); //V_COMP_ID 			
// 					cs.setString(2, V_TYPE); //V_TYPE 				
// 					cs.setString(3, V_BS_YEAR); //V_BS_YEAR 			
// 					cs.setString(4, V_ITEM_CD); //V_ITEM_CD 			
// 					cs.setString(5, V_ITEM_NM); //V_ITEM_NM 			
// 					cs.setString(6, V_GROUP_TYPE_CD); //V_GROUP_TYPE_CD 	
// 					cs.setString(7, V_IV_TYPE); //V_IV_TYPE 			
// 					cs.setString(8, V_M_BP_CD); //V_M_BP_CD			
// 					cs.setString(9, V_MAKER); //V_MAKER 			
// 					cs.setString(10, V_ORIGIN); //V_ORIGIN 			
// 					cs.setString(11, V_REGION_FT); //V_REGION_FT 		
// 					cs.setString(12, V_CAPA_MT_YR); //V_CAPA_MT_YR 		
// 					cs.setString(13, V_OLD_ITEM_CD); //V_OLD_ITEM_CD 		
// 					cs.setString(14, V_HSM_ITEM_CD); //V_HSM_ITEM_CD 		
// 					cs.setString(15, V_GRADE); //V_GRADE 			
// 					cs.setString(16, V_MNTH_USE); //V_MNTH_USE 			
// 					cs.setString(17, V_SL_PER); //V_SL_PER 			
// 					cs.setString(18, V_FL_PER); //V_FL_PER 			
// 					cs.setString(19, V_MAT_DEV_PER); //V_MAT_DEV_PER 		
// 					cs.setString(20, V_TPE_PER); //V_TPE_PER 			
// 					cs.setString(21, V_EXWILL_PER); //V_EXWILL_PER 		
// 					cs.setString(22, ""); //V_APPLY_ITEM_CD
// 					cs.setString(23, V_USR_ID); //V_USR_ID 	
// 					cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
// 					cs.executeQuery();
// 				}
// 			} else {
// 				JSONParser parser = new JSONParser();
// 				Object obj = parser.parse(jsonData);
// 				JSONObject jsondata = (JSONObject) obj;
				
// 				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
// 				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
// 				String V_HSM_ITEM_CD = jsondata.get("HSM_ITEM_CD") == null ? "" : jsondata.get("HSM_ITEM_CD").toString();
// 				String V_OLD_ITEM_CD = jsondata.get("OLD_ITEM_CD") == null ? "" : jsondata.get("OLD_ITEM_CD").toString();
// 				String V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
// 				String V_GROUP_TYPE_CD = jsondata.get("GROUP_TYPE_CD") == null ? "" : jsondata.get("GROUP_TYPE_CD").toString();
// 				String V_GRADE = jsondata.get("GRADE") == null ? "" : jsondata.get("GRADE").toString();
// 				String V_IV_TYPE = jsondata.get("IV_TYPE") == null ? "" : jsondata.get("IV_TYPE").toString();
// 				String V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
// 				String V_MAKER = jsondata.get("MAKER") == null ? "" : jsondata.get("MAKER").toString();
// 				String V_ORIGIN = jsondata.get("ORIGIN") == null ? "" : jsondata.get("ORIGIN").toString();
// 				String V_REGION_FT = jsondata.get("REGION_FT") == null ? "" : jsondata.get("REGION_FT").toString();
// 				String V_CAPA_MT_YR = jsondata.get("CAPA_MT_YR") == null ? "" : jsondata.get("CAPA_MT_YR").toString();
// 				String V_MNTH_USE = jsondata.get("MNTH_USE") == null ? "" : jsondata.get("MNTH_USE").toString();
				
// 				String V_SL_PER = jsondata.get("SL_PER") == null ? "" : jsondata.get("SL_PER").toString();
// 				String V_FL_PER = jsondata.get("FL_PER") == null ? "" : jsondata.get("FL_PER").toString();
// 				String V_MAT_DEV_PER = jsondata.get("MAT_DEV_PER") == null ? "" : jsondata.get("MAT_DEV_PER").toString();
// 				String V_TPE_PER = jsondata.get("TPE_PER") == null ? "" : jsondata.get("TPE_PER").toString();
// 				String V_EXWILL_PER = jsondata.get("EXWILL_PER") == null ? "" : jsondata.get("EXWILL_PER").toString();
				
// 				cs = conn.prepareCall("call USP_V_ALTMT_ITEM_MST(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
// 				cs.setString(1, V_COMP_ID); //V_COMP_ID 			
// 				cs.setString(2, V_TYPE); //V_TYPE 				
// 				cs.setString(3, V_BS_YEAR); //V_BS_YEAR 			
// 				cs.setString(4, V_ITEM_CD); //V_ITEM_CD 			
// 				cs.setString(5, V_ITEM_NM); //V_ITEM_NM 			
// 				cs.setString(6, V_GROUP_TYPE_CD); //V_GROUP_TYPE_CD 	
// 				cs.setString(7, V_IV_TYPE); //V_IV_TYPE 			
// 				cs.setString(8, V_M_BP_CD); //V_M_BP_CD			
// 				cs.setString(9, V_MAKER); //V_MAKER 			
// 				cs.setString(10, V_ORIGIN); //V_ORIGIN 			
// 				cs.setString(11, V_REGION_FT); //V_REGION_FT 		
// 				cs.setString(12, V_CAPA_MT_YR); //V_CAPA_MT_YR 		
// 				cs.setString(13, V_OLD_ITEM_CD); //V_OLD_ITEM_CD 		
// 				cs.setString(14, V_HSM_ITEM_CD); //V_HSM_ITEM_CD 		
// 				cs.setString(15, V_GRADE); //V_GRADE 			
// 				cs.setString(16, V_MNTH_USE); //V_MNTH_USE 			
// 				cs.setString(17, V_SL_PER); //V_SL_PER 			
// 				cs.setString(18, V_FL_PER); //V_FL_PER 			
// 				cs.setString(19, V_MAT_DEV_PER); //V_MAT_DEV_PER 		
// 				cs.setString(20, V_TPE_PER); //V_TPE_PER 			
// 				cs.setString(21, V_EXWILL_PER); //V_EXWILL_PER 		
// 				cs.setString(22, ""); //V_APPLY_ITEM_CD
// 				cs.setString(23, V_USR_ID); //V_USR_ID 	
// 				cs.registerOutParameter(24, com.tmax.tibero.TbTypes.CURSOR);
// 				cs.executeQuery();
// 			}
			
// 			response.setContentType("text/plain; charset=UTF-8");
// 			PrintWriter pw = response.getWriter();
// 			pw.print("success");
// 			pw.flush();
// 			pw.close();
//			}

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

<%!
	void callProcedure(CallableStatement cs, String V_TYPE, String V_DOC_NO, String V_MAKER, String V_ITEM_CD, String V_ITEM_NM, String V_CHG_ITEM_CD, String V_CHG_ITEM_NM, String V_ORIGIN, String V_SUMMARY, String V_USE_YN, String V_YS_YN, String V_REQ_DEPT_NM, String V_QC_REASON, String V_APPROV_DT, String V_USR_ID, String V_USR_NM) throws Exception{
		cs.setString(1, V_TYPE);
		cs.setString(2, V_DOC_NO);
		cs.setString(3, V_MAKER);
		cs.setString(4, V_ITEM_CD);
		cs.setString(5, V_ITEM_NM);
		cs.setString(6, V_CHG_ITEM_CD);
		cs.setString(7, V_CHG_ITEM_NM);
		cs.setString(8, V_ORIGIN);
		cs.setString(9, V_SUMMARY);
		cs.setString(10, V_USE_YN);
		cs.setString(11, V_YS_YN);
		cs.setString(12, V_REQ_DEPT_NM);
		cs.setString(13, V_QC_REASON);
		cs.setString(14, V_APPROV_DT);
		cs.setString(15, V_USR_ID);
		cs.setString(16, V_USR_NM);
		cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
		cs.executeQuery();
	}
	
	void callProcedure2(CallableStatement cs, String V_COMP_ID, String V_TYPE, String V_YYYYMM, String V_ITEM_CD, String V_SEQ, String V_OCCUR_COMP_ID, String V_S_BP_NM, String V_MAKER, String V_BAD_TEXT, String V_BAD_REASON, String V_MIX_NM, String V_BAD_WEIGHT, String V_OCCUR_LOT, String V_CLAIM_AMT, String V_USR_ID) throws Exception{
		cs.setString(1, V_COMP_ID);
		cs.setString(2, V_TYPE);
		cs.setString(3, V_YYYYMM);
		cs.setString(4, V_ITEM_CD);
		cs.setString(5, V_SEQ);
		cs.setString(6, V_OCCUR_COMP_ID);
		cs.setString(7, V_S_BP_NM);
		cs.setString(8, V_MAKER);
		cs.setString(9, V_BAD_TEXT);
		cs.setString(10, V_BAD_REASON);
		cs.setString(11, V_MIX_NM);
		cs.setString(12, V_BAD_WEIGHT);
		cs.setString(13, V_OCCUR_LOT);
		cs.setString(14, V_CLAIM_AMT);
		cs.setString(15, V_USR_ID);
		cs.executeQuery();
	}
%>

