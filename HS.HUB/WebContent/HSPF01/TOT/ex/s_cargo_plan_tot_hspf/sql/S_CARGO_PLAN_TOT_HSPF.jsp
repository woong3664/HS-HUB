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
<%@ page import="java.lang.reflect.InvocationTargetException"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.Map"%>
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
		String V_LOAD_NO = request.getParameter("V_LOAD_NO") == null ? "" : request.getParameter("V_LOAD_NO").toUpperCase();
		String V_LOAD_NM = request.getParameter("V_LOAD_NM") == null ? "" : request.getParameter("V_LOAD_NM");
		String V_LEN_UNIT = request.getParameter("V_LEN_UNIT") == null ? "" : request.getParameter("V_LEN_UNIT");
		String V_WGT_UNIT = request.getParameter("V_WGT_UNIT") == null ? "" : request.getParameter("V_WGT_UNIT");
		String V_LOAD_TYPE = request.getParameter("V_LOAD_TYPE") == null ? "" : request.getParameter("V_LOAD_TYPE");
		String V_CONT_TYPE = request.getParameter("V_CONT_TYPE") == null ? "" : request.getParameter("V_CONT_TYPE");
		String V_PALLET_TYPE = request.getParameter("V_PALLET_TYPE") == null ? "" : request.getParameter("V_PALLET_TYPE");
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD");
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
		String V_ETD = request.getParameter("V_ETD") == null ? "" : request.getParameter("V_ETD").substring(0, 10);
		String V_REMARK = request.getParameter("V_REMARK") == null ? "" : request.getParameter("V_REMARK");

		String V_INSRT_DT_FR = request.getParameter("W_INSRT_DT_FR") == null ? "" : request.getParameter("W_INSRT_DT_FR").substring(0, 10);
		String V_INSRT_DT_TO = request.getParameter("W_INSRT_DT_TO") == null ? "" : request.getParameter("W_INSRT_DT_TO").substring(0, 10);

		String V_LOAD_NO2 = "";

		//저장
		if (V_TYPE.equals("I") || V_TYPE.equals("U")) {

			cs = conn.prepareCall("call USP_S_CARGO_PLAN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_COMP_ID
			cs.setString(2, V_COMP_ID);//
			cs.setString(3, V_LOAD_NO);//V_LOAD_NO
			cs.setString(4, "");//V_LOAD_SEQ
			cs.setString(5, V_LOAD_NM);//V_LOAD_NM
			cs.setString(6, V_LEN_UNIT);//V_LEN_UNIT
			cs.setString(7, V_WGT_UNIT);//V_WGT_UNIT
			cs.setString(8, V_LOAD_TYPE);//V_LOAD_TYPE
			cs.setString(9, V_CONT_TYPE);//V_CONT_TYPE
			cs.setString(10, V_PALLET_TYPE);//V_PALLET_TYPE
			cs.setString(11, V_S_BP_CD);//V_S_BP_CD
			cs.setString(12, V_S_BP_NM);//V_S_BP_NM
			cs.setString(13, V_ETD);//V_ETD
			cs.setString(14, V_REMARK);//V_REMARK
			cs.setString(15, "");//V_INSRT_DT_FR
			cs.setString(16, "");//V_INSRT_DT_TO
			cs.setString(17, "");//V_ITEM_CD
			cs.setString(18, "");//V_ITEM_NM
			cs.setString(19, "");//V_LEN
			cs.setString(20, "");//V_WIDTH
			cs.setString(21, "");//V_HEIGHT
			cs.setString(22, "");//V_WEIGHT
			cs.setString(23, "");//V_QTY
			cs.setString(24, "");//V_STK_YN
			cs.setString(25, "");//V_BOT_ONLY_YN
			cs.setString(26, "");//V_ROT_ORIEN
			cs.setString(27, "");//V_M_BP_CD
			cs.setString(28, "");//V_DLV_QTY
			cs.setString(29, "");//V_SHIP_ID
			cs.setString(30, "");//V_PARAM4
			cs.setString(31, "");//V_PARAM5
			cs.setString(32, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(33, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(33);

			while (rs.next()) {
				V_LOAD_NO2 = rs.getString("LOAD_NO");
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_LOAD_NO2);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("SP2")) {
			String V_DLVY_AVL_DT_FR = request.getParameter("V_DLV_DT_FR") == null ? "" : request.getParameter("V_DLV_DT_FR").substring(0, 10);
			String V_DLVY_AVL_DT_TO = request.getParameter("V_DLV_DT_TO") == null ? "" : request.getParameter("V_DLV_DT_TO").substring(0, 10);
			String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO");
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
			
			cs = conn.prepareCall("call USP_SUPDLV_SELECT_CARGO(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, V_DLVY_AVL_DT_FR);//V_DLVY_AVL_DT_FR			
			cs.setString(4, V_DLVY_AVL_DT_TO);//V_DLVY_AVL_DT_TO			
			cs.setString(5, V_PO_NO);//V_PO_NO
			cs.setString(6, "");//V_ASN_NO	
			cs.setString(7, "");//V_M_BP_NM	
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD
			cs.setString(9, V_ITEM_NM);//V_ITEM_NM
			cs.setString(10, "");//V_PLANT_CD
			cs.setString(11, "");//V_BP_CD
			cs.setString(12, "");//V_PARAM1
			cs.setString(13, "");//V_PARAM2
			cs.setString(14, "");//V_PARAM3
			cs.setString(15, "");//V_PARAM4
			cs.setString(16, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PLANT_NM", rs.getString("PLANT_NM"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("DLVY_AVL_DT", rs.getString("DLVY_AVL_DT"));
				subObject.put("DLVY_AVL_QTY", rs.getString("DLVY_AVL_QTY"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
				subObject.put("DLVY_HOPE_DT", rs.getString("DLVY_HOPE_DT"));
				subObject.put("GR_QTY", rs.getString("GR_QTY"));
				subObject.put("REMAIN_QTY", rs.getString("REMAIN_QTY"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("LEN", rs.getString("LEN"));
				subObject.put("WIDTH", rs.getString("WIDTH"));
				subObject.put("HEIGHT", rs.getString("HEIGHT"));
				subObject.put("WEIGHT", rs.getString("WEIGHT"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("UNIT_WGT", rs.getString("UNIT_WGT"));
				subObject.put("BOX_PACK_QTY", rs.getString("BOX_PACK_QTY"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("SP3")) {
			String V_DLVY_AVL_DT_FR = request.getParameter("V_DLV_DT_FR") == null ? "" : request.getParameter("V_DLV_DT_FR").substring(0, 10);
			String V_DLVY_AVL_DT_TO = request.getParameter("V_DLV_DT_TO") == null ? "" : request.getParameter("V_DLV_DT_TO").substring(0, 10);
			String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO");
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
			
			cs = conn.prepareCall("call USP_SUPDLV_SELECT_CARGO(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, V_DLVY_AVL_DT_FR);//V_DLVY_AVL_DT_FR			
			cs.setString(4, V_DLVY_AVL_DT_TO);//V_DLVY_AVL_DT_TO			
			cs.setString(5, V_PO_NO);//V_PO_NO
			cs.setString(6, "");//V_ASN_NO	
			cs.setString(7, "");//V_M_BP_NM	
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD
			cs.setString(9, V_ITEM_NM);//V_ITEM_NM
			cs.setString(10, "");//V_PLANT_CD
			cs.setString(11, "");//V_BP_CD
			cs.setString(12, "");//V_PARAM1
			cs.setString(13, "");//V_PARAM2
			cs.setString(14, "");//V_PARAM3
			cs.setString(15, "");//V_PARAM4
			cs.setString(16, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(17);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_DT", rs.getString("PO_DT"));
				subObject.put("PLANT_NM", rs.getString("PLANT_NM"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("OC_DLV_DT", rs.getString("OC_DLV_DT"));
				subObject.put("DLV_DT", rs.getString("DLV_DT"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("MID_PACK_QTY", rs.getString("MID_PACK_QTY"));
				subObject.put("BOX_QTY", rs.getString("BOX_QTY"));
				subObject.put("LEN", rs.getString("LEN"));
				subObject.put("WIDTH", rs.getString("WIDTH"));
				subObject.put("HEIGHT", rs.getString("HEIGHT"));
				subObject.put("WEIGHT", rs.getString("WEIGHT"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("UNIT_WGT", rs.getString("UNIT_WGT"));
				subObject.put("BOX_PACK_QTY", rs.getString("BOX_PACK_QTY"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("SH") || V_TYPE.equals("D") || V_TYPE.equals("SP")) {
			
			cs = conn.prepareCall("call USP_S_CARGO_PLAN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_COMP_ID
			cs.setString(2, V_COMP_ID);//
			cs.setString(3, V_LOAD_NO);//V_LOAD_NO
			cs.setString(4, "");//V_LOAD_SEQ
			cs.setString(5, V_LOAD_NM);//V_LOAD_NM
			cs.setString(6, V_LEN_UNIT);//V_LEN_UNIT
			cs.setString(7, V_WGT_UNIT);//V_WGT_UNIT
			cs.setString(8, V_LOAD_TYPE);//V_LOAD_TYPE
			cs.setString(9, V_CONT_TYPE);//V_CONT_TYPE
			cs.setString(10, V_PALLET_TYPE);//V_PALLET_TYPE
			cs.setString(11, V_S_BP_CD);//V_S_BP_CD
			cs.setString(12, V_S_BP_NM);//V_S_BP_NM
			cs.setString(13, V_ETD);//V_ETD
			cs.setString(14, V_REMARK);//V_REMARK
			cs.setString(15, V_INSRT_DT_FR);//V_INSRT_DT_FR
			cs.setString(16, V_INSRT_DT_TO);//V_INSRT_DT_TO
			cs.setString(17, "");//V_ITEM_CD
			cs.setString(18, "");//V_ITEM_NM
			cs.setString(19, "");//V_LEN
			cs.setString(20, "");//V_WIDTH
			cs.setString(21, "");//V_HEIGHT
			cs.setString(22, "");//V_WEIGHT
			cs.setString(23, "");//V_QTY
			cs.setString(24, "");//V_STK_YN
			cs.setString(25, "");//V_BOT_ONLY_YN
			cs.setString(26, "");//V_ROT_ORIEN
			cs.setString(27, "");//V_M_BP_CD
			cs.setString(28, "");//V_DLV_QTY
			cs.setString(29, "");//V_SHIP_ID
			cs.setString(30, "");//V_PARAM4
			cs.setString(31, "");//V_PARAM5
			cs.setString(32, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(33, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			if (V_TYPE.equals("SH")) {

				rs = (ResultSet) cs.getObject(33);

				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("LOAD_NO", rs.getString("LOAD_NO"));
					subObject.put("LOAD_NM", rs.getString("LOAD_NM"));
					subObject.put("LEN_UNIT", rs.getString("LEN_UNIT"));
					subObject.put("WGT_UNIT", rs.getString("WGT_UNIT"));
					subObject.put("LOAD_TYPE", rs.getString("LOAD_TYPE"));
					subObject.put("CONT_TYPE", rs.getString("CONT_TYPE"));
					subObject.put("PALLET_TYPE", rs.getString("PALLET_TYPE"));
					subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
					subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
					subObject.put("ETD", rs.getString("ETD"));
					subObject.put("REMARK", rs.getString("REMARK"));

					jsonArray.add(subObject);
				}

				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				// 				System.out.println(jsonObject);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			}

			if (V_TYPE.equals("SP")) {

				rs = (ResultSet) cs.getObject(33);

				while (rs.next()) {
					subObject = new JSONObject();
					subObject.put("LOAD_NO", rs.getString("LOAD_NO"));
					subObject.put("LOAD_NM", rs.getString("LOAD_NM"));
					subObject.put("LOAD_TYPE", rs.getString("LOAD_TYPE"));
					subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
					subObject.put("REMARK", rs.getString("REMARK"));
					subObject.put("CONT_TYPE", rs.getString("CONT_TYPE"));
					subObject.put("INSRT_DT", rs.getString("INSRT_DT"));
					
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
		} else if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_S_CARGO_PLAN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_COMP_ID
			cs.setString(2, V_COMP_ID);//
			cs.setString(3, V_LOAD_NO);//V_LOAD_NO
			cs.setString(4, "");//V_LOAD_SEQ
			cs.setString(5, "");//V_LOAD_NM
			cs.setString(6, "");//V_LEN_UNIT
			cs.setString(7, "");//V_WGT_UNIT
			cs.setString(8, "");//V_LOAD_TYPE
			cs.setString(9, "");//V_CONT_TYPE
			cs.setString(10, "");//V_PALLET_TYPE
			cs.setString(11, "");//V_S_BP_CD
			cs.setString(12, "");//V_S_BP_NM
			cs.setString(13, "");//V_ETD
			cs.setString(14, "");//V_REMARK
			cs.setString(15, "");//V_INSRT_DT_FR
			cs.setString(16, "");//V_INSRT_DT_TO
			cs.setString(17, "");//V_ITEM_CD
			cs.setString(18, "");//V_ITEM_NM
			cs.setString(19, "");//V_LEN
			cs.setString(20, "");//V_WIDTH
			cs.setString(21, "");//V_HEIGHT
			cs.setString(22, "");//V_WEIGHT
			cs.setString(23, "");//V_QTY
			cs.setString(24, "");//V_STK_YN
			cs.setString(25, "");//V_BOT_ONLY_YN
			cs.setString(26, "");//V_ROT_ORIEN
			cs.setString(27, "");//V_M_BP_CD
			cs.setString(28, "");//V_DLV_QTY
			cs.setString(29, "");//V_SHIP_ID
			cs.setString(30, "");//V_PARAM4
			cs.setString(31, "");//V_PARAM5
			cs.setString(32, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(33, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(33);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LOAD_NO", rs.getString("LOAD_NO"));
				subObject.put("LOAD_SEQ", rs.getString("LOAD_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("LEN", rs.getString("LEN"));
				subObject.put("WIDTH", rs.getString("WIDTH"));
				subObject.put("HEIGHT", rs.getString("HEIGHT"));
				subObject.put("WEIGHT", rs.getString("WEIGHT"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("STK_YN", rs.getString("STK_YN"));
				subObject.put("BOT_ONLY_YN", rs.getString("BOT_ONLY_YN"));
				subObject.put("ROT_ORIEN", rs.getString("ROT_ORIEN"));
				subObject.put("SHIP_ID", rs.getString("SHIP_ID"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("BOX_PACK_QTY", rs.getString("BOX_PACK_QTY"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("UNIT_WGT", rs.getString("UNIT_WGT"));
				subObject.put("DLV_QTY", rs.getString("DLV_QTY"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			// 			System.out.println(jsonObject);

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

			// 			System.out.println(jsonData);

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String V_LOAD_SEQ = hashMap.get("LOAD_SEQ") == null ? "" : hashMap.get("LOAD_SEQ").toString();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_LEN = hashMap.get("LEN") == null ? "" : hashMap.get("LEN").toString();
					String V_WIDTH = hashMap.get("WIDTH") == null ? "" : hashMap.get("WIDTH").toString();
					String V_HEIGHT = hashMap.get("HEIGHT") == null ? "" : hashMap.get("HEIGHT").toString();
					String V_WEIGHT = hashMap.get("WEIGHT") == null ? "" : hashMap.get("WEIGHT").toString();
					String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
					String V_STK_YN = hashMap.get("STK_YN") == null ? "" : hashMap.get("STK_YN").toString();
					String V_BOT_ONLY_YN = hashMap.get("BOT_ONLY_YN") == null ? "" : hashMap.get("BOT_ONLY_YN").toString();
					String V_ROT_ORIEN = hashMap.get("ROT_ORIEN") == null ? "" : hashMap.get("ROT_ORIEN").toString();
					String V_SHIP_ID = hashMap.get("SHIP_ID") == null ? "" : hashMap.get("SHIP_ID").toString();
					String V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String V_DLV_QTY = hashMap.get("DLV_QTY") == null ? "" : hashMap.get("DLV_QTY").toString();
					
					cs = conn.prepareCall("call USP_S_CARGO_PLAN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_COMP_ID
					cs.setString(2, V_COMP_ID);//
					cs.setString(3, V_LOAD_NO);//V_LOAD_NO
					cs.setString(4, V_LOAD_SEQ);//V_LOAD_SEQ
					cs.setString(5, "");//V_LOAD_NM
					cs.setString(6, "");//V_LEN_UNIT
					cs.setString(7, "");//V_WGT_UNIT
					cs.setString(8, "");//V_LOAD_TYPE
					cs.setString(9, "");//V_CONT_TYPE
					cs.setString(10, "");//V_PALLET_TYPE
					cs.setString(11, "");//V_S_BP_CD
					cs.setString(12, "");//V_S_BP_NM
					cs.setString(13, "");//V_ETD
					cs.setString(14, "");//V_REMARK
					cs.setString(15, "");//V_INSRT_DT_FR
					cs.setString(16, "");//V_INSRT_DT_TO
					cs.setString(17, V_ITEM_CD);//V_ITEM_CD
					cs.setString(18, "");//V_ITEM_NM
					cs.setString(19, V_LEN);//V_LEN
					cs.setString(20, V_WIDTH);//V_WIDTH
					cs.setString(21, V_HEIGHT);//V_HEIGHT
					cs.setString(22, V_WEIGHT);//V_WEIGHT
					cs.setString(23, V_QTY);//V_QTY
					cs.setString(24, V_STK_YN);//V_STK_YN
					cs.setString(25, V_BOT_ONLY_YN);//V_BOT_ONLY_YN
					cs.setString(26, V_ROT_ORIEN);//V_ROT_ORIEN
					cs.setString(27, V_M_BP_CD);//V_M_BP_CD
					cs.setString(28, V_DLV_QTY);//V_DLV_QTY
					cs.setString(29, V_SHIP_ID);//V_SHIP_ID
					cs.setString(30, "");//V_PARAM4
					cs.setString(31, "");//V_PARAM5
					cs.setString(32, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(33, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_LOAD_SEQ = jsondata.get("LOAD_SEQ") == null ? "" : jsondata.get("LOAD_SEQ").toString();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_LEN = jsondata.get("LEN") == null ? "" : jsondata.get("LEN").toString();
				String V_WIDTH = jsondata.get("WIDTH") == null ? "" : jsondata.get("WIDTH").toString();
				String V_HEIGHT = jsondata.get("HEIGHT") == null ? "" : jsondata.get("HEIGHT").toString();
				String V_WEIGHT = jsondata.get("WEIGHT") == null ? "" : jsondata.get("WEIGHT").toString();
				String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
				String V_STK_YN = jsondata.get("STK_YN") == null ? "" : jsondata.get("STK_YN").toString();
				String V_BOT_ONLY_YN = jsondata.get("BOT_ONLY_YN") == null ? "" : jsondata.get("BOT_ONLY_YN").toString();
				String V_ROT_ORIEN = jsondata.get("ROT_ORIEN") == null ? "" : jsondata.get("ROT_ORIEN").toString();
				String V_SHIP_ID = jsondata.get("SHIP_ID") == null ? "" : jsondata.get("SHIP_ID").toString();
				String V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String V_DLV_QTY = jsondata.get("DLV_QTY") == null ? "" : jsondata.get("DLV_QTY").toString();
				
				cs = conn.prepareCall("call USP_S_CARGO_PLAN_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_COMP_ID
				cs.setString(2, V_COMP_ID);//
				cs.setString(3, V_LOAD_NO);//V_LOAD_NO
				cs.setString(4, V_LOAD_SEQ);//V_LOAD_SEQ
				cs.setString(5, "");//V_LOAD_NM
				cs.setString(6, "");//V_LEN_UNIT
				cs.setString(7, "");//V_WGT_UNIT
				cs.setString(8, "");//V_LOAD_TYPE
				cs.setString(9, "");//V_CONT_TYPE
				cs.setString(10, "");//V_PALLET_TYPE
				cs.setString(11, "");//V_S_BP_CD
				cs.setString(12, "");//V_S_BP_NM
				cs.setString(13, "");//V_ETD
				cs.setString(14, "");//V_REMARK
				cs.setString(15, "");//V_INSRT_DT_FR
				cs.setString(16, "");//V_INSRT_DT_TO
				cs.setString(17, V_ITEM_CD);//V_ITEM_CD
				cs.setString(18, "");//V_ITEM_NM
				cs.setString(19, V_LEN);//V_LEN
				cs.setString(20, V_WIDTH);//V_WIDTH
				cs.setString(21, V_HEIGHT);//V_HEIGHT
				cs.setString(22, V_WEIGHT);//V_WEIGHT
				cs.setString(23, V_QTY);//V_QTY
				cs.setString(24, V_STK_YN);//V_STK_YN
				cs.setString(25, V_BOT_ONLY_YN);//V_BOT_ONLY_YN
				cs.setString(26, V_ROT_ORIEN);//V_ROT_ORIEN
				cs.setString(27, V_M_BP_CD);//V_M_BP_CD
				cs.setString(28, V_DLV_QTY);//V_DLV_QTY
				cs.setString(29, V_SHIP_ID);//V_SHIP_ID
				cs.setString(30, "");//V_PARAM4
				cs.setString(31, "");//V_PARAM5
				cs.setString(32, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(33, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			}
		} else if (V_TYPE.equals("DEL_CHECK")) {

			cs = conn.prepareCall("call USP_003_S_CARGO_DEL_CHECK(?,?,?)");
			cs.registerOutParameter(1, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_LOAD_NO);//3, V_LOAD_NO
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(1);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DELETE_FLAG", rs.getString("DELETE_FLAG"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			// 			System.out.println(jsonObject);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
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
		if (cs != null)
			try {
				cs.close();
			} catch (SQLException ex) {
			}
		if (cs2 != null)
			try {
				cs2.close();
			} catch (SQLException ex) {
			}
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


