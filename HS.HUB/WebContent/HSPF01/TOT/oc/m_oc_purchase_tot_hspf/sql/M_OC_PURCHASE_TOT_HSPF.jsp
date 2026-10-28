<%@page language="java" contentType="text/html; charset=UTF-8"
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
<%@include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.sql.*"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.Enumeration"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.TreeMap"%>
<%@ page import="java.net.*"%>
<%@ page import="java.io.*"%>
<%@ page import="java.lang.reflect.InvocationTargetException"%>
<%@ page import="java.util.ArrayList"%>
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
		String V_TYPE = request.getParameter("V_TYPE").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
		String V_GROUP_TYPE_CD = request.getParameter("V_GROUP_TYPE_CD") == null ? "" : request.getParameter("V_GROUP_TYPE_CD");

		String u_na_dt_to = request.getParameter("u_na_dt_to") == null ? "" : request.getParameter("u_na_dt_to").substring(0, 10);
		String u_na_dt_from = request.getParameter("u_na_dt_from") == null ? "" : request.getParameter("u_na_dt_from").substring(0, 10);
		String u_dt_to = request.getParameter("u_dt_to") == null ? "" : request.getParameter("u_dt_to").substring(0, 10);
		String u_dt_from = request.getParameter("u_dt_from") == null ? "" : request.getParameter("u_dt_from").substring(0, 10);
		String u_po_no = request.getParameter("u_po_no") == null ? "" : request.getParameter("u_po_no");
		String poradio = request.getParameter("poradio") == null ? "" : request.getParameter("poradio");

		String V_chk_AA = request.getParameter("V_chk_AA") == null ? "" : request.getParameter("V_chk_AA");
		String V_chk_AU = request.getParameter("V_chk_AU") == null ? "" : request.getParameter("V_chk_AU");
		String V_chk_AM = request.getParameter("V_chk_AM") == null ? "" : request.getParameter("V_chk_AM");
		String V_chk_TN = request.getParameter("V_chk_TN") == null ? "" : request.getParameter("V_chk_TN");
		String V_chk_MI = request.getParameter("V_chk_MI") == null ? "" : request.getParameter("V_chk_MI");
		String V_chk_NM = request.getParameter("V_chk_NM") == null ? "" : request.getParameter("V_chk_NM");
		String V_chk_AB = request.getParameter("V_chk_AB") == null ? "" : request.getParameter("V_chk_AB");
		String V_PLANT_CD = "";

		String V_PO_DT = request.getParameter("V_PO_DT");
		if (V_PO_DT != null && V_PO_DT.length() > 10) {
			V_PO_DT = V_PO_DT.substring(0, 10);
		}

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE); //V_TYPE
			cs.setString(2, u_po_no); //V_PO_NO
			cs.setString(3, u_na_dt_from); //V_PO_DT_FROM
			cs.setString(4, u_na_dt_to); //V_PO_DT_TO
			cs.setString(5, u_dt_from); //V_DLVY_DT_FROM
			cs.setString(6, u_dt_to); //V_DLVY_DT_TO
			cs.setString(7, poradio); //V_PO_YN
			cs.setString(8, V_chk_AA); //V_CHECK_AA
			cs.setString(9, V_chk_AU); //V_CHECK_AU
			cs.setString(10, V_chk_AM); //V_CHECK_AM
			cs.setString(11, V_chk_TN); //V_CHECK_TN
			cs.setString(12, V_ITEM_CD); //V_ITEM_CD
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, V_USR_ID); //V_USR_ID
			cs.setString(15, V_BP_CD); //V_M_BP_CD
			cs.setString(16, ""); //V_NEW_PO_NO
			cs.setString(17, ""); //V_PO_SEQ
			cs.setString(18, ""); //V_PO_DT
			cs.setString(19, ""); //V_PO_QTY
			cs.setString(20, ""); //V_DLV_DT
			cs.setString(21, V_GROUP_TYPE_CD); //V_GROUP_TYPE_CD
			cs.setString(22, V_chk_MI); //V_CHECK_MI
			cs.setString(23, V_chk_NM); //V_CHECK_NM
			cs.setString(24, V_chk_AB); //V_CHECK_AB
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_CFM", rs.getString("PO_CFM"));
				subObject.put("PO_YN", rs.getString("PO_YN"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", Integer.parseInt(rs.getString("PO_SEQ")));
				subObject.put("PO_DT", rs.getString("PO_DT").substring(0, 10));
				subObject.put("PLANT_CD", rs.getString("PLANT_CD"));
				subObject.put("BP_ITEM_CD", rs.getString("BP_ITEM_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("SPEC", rs.getString("SPEC"));
				subObject.put("SL_QTY", rs.getFloat("SL_QTY"));
				subObject.put("SL_PRC", rs.getFloat("SL_PRC"));
				subObject.put("SL_AMT", rs.getFloat("SL_AMT"));
				subObject.put("BASE_SL_PRC", rs.getFloat("BASE_SL_PRC"));
				subObject.put("OC_DLV_DT", rs.getString("OC_DLV_DT").substring(0, 10));
				subObject.put("DLV_DT", rs.getString("DLV_DT").substring(0, 10));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("M_PRC", rs.getFloat("M_PRC"));
				subObject.put("PLANT_NM", rs.getString("PLANT_NM"));

				subObject.put("ASN_YN", rs.getString("ASN_YN"));
				subObject.put("MID_PACK_QTY", rs.getString("MID_PACK_QTY"));
				subObject.put("PO_NO2", rs.getString("PO_NO2"));
				subObject.put("PO_SEQ2", rs.getString("PO_SEQ2"));
				subObject.put("HS_PO_NO", rs.getString("HS_PO_NO"));
				subObject.put("HS_PO_SEQ", rs.getString("HS_PO_SEQ"));
				subObject.put("GROUP_TYPE_CD", rs.getString("GROUP_TYPE_CD"));
				subObject.put("GROUP_TYPE_NM", rs.getString("GROUP_TYPE_NM"));
				subObject.put("BOX_QTY", rs.getString("BOX_QTY"));
				subObject.put("SO_YN", rs.getString("SO_YN"));
				subObject.put("INV_QTY", rs.getString("INV_QTY"));
				subObject.put("INV_YN", rs.getString("INV_YN"));
				subObject.put("ASN_GR_QTY", rs.getString("ASN_GR_QTY"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));

				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("ITEM")) {
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
			
			String sql = ""; 
			sql += " SELECT DISTINCT B.ITEM_CD, B.ITEM_NM "; 
			sql += " FROM B_ITEM_SALE_HSPF A ";
			sql += " INNER JOIN B_ITEM_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.ITEM_CD = B.ITEM_CD ";
			sql += " WHERE BP_CD LIKE '%" + V_BP_CD + "%' ";
			sql += " AND B.ITEM_CD LIKE '%" + V_ITEM_CD + "%' ";
			sql += " AND UPPER(B.ITEM_NM) LIKE '%" + V_ITEM_NM + "%' ";
			sql += " AND NVL(B.USE_YN,'N') = 'Y' "; 
			sql += " ORDER BY B.ITEM_CD "; 

			rs = stmt.executeQuery(sql);
			
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("W_ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("W_ITEM_NM", rs.getString("ITEM_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("ITEM_MAP")) {
			String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO");
			String V_PO_SEQ = request.getParameter("V_PO_SEQ") == null ? "" : request.getParameter("V_PO_SEQ");
			
			cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE); //V_TYPE
			cs.setString(2, V_PO_NO); //V_PO_NO
			cs.setString(3, ""); //V_PO_DT_FROM
			cs.setString(4, ""); //V_PO_DT_TO
			cs.setString(5, ""); //V_DLVY_DT_FROM
			cs.setString(6, ""); //V_DLVY_DT_TO
			cs.setString(7, ""); //V_PO_YN
			cs.setString(8, ""); //V_CHECK_AA
			cs.setString(9, ""); //V_CHECK_AU
			cs.setString(10, ""); //V_CHECK_AM
			cs.setString(11, ""); //V_CHECK_TN
			cs.setString(12, V_ITEM_CD); //V_ITEM_CD
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, V_USR_ID); //V_USR_ID
			cs.setString(15, ""); //V_M_BP_CD
			cs.setString(16, ""); //V_NEW_PO_NO
			cs.setString(17, V_PO_SEQ); //V_PO_SEQ
			cs.setString(18, ""); //V_PO_DT
			cs.setString(19, ""); //V_PO_QTY
			cs.setString(20, ""); //V_DLV_DT
			cs.setString(21, ""); //V_GROUP_TYPE_CD
			cs.setString(22, ""); //V_TEMP
			cs.setString(23, ""); //V_CHECK_NM
			cs.setString(24, ""); //V_CHECK_AB
			cs.executeQuery();

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("HSTN")) {
			/*애니링크 시작*/
			JSONObject anyObject = new JSONObject();
			JSONArray anyArray = new JSONArray();
			JSONObject anySubObject = new JSONObject();

			URL url = new URL("http://123.142.124.155:8088/http/hstn_hsn_po");

			URLConnection con = url.openConnection();
			con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
			con.setDoOutput(true);

			anySubObject.put("USR_ID", "admin1");
			anySubObject.put("TYPE", "1");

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

		} else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			String NEW_MAST_PO_NO = "";
			String NEW_PO_NO = "";
			String NEW_PO_FLAG = "N";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_PO_NO = hashMap.get("PO_NO") == null ? "" : hashMap.get("PO_NO").toString();
					String V_PO_SEQ = hashMap.get("PO_SEQ") == null ? "" : hashMap.get("PO_SEQ").toString();
					String V_M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String SL_QTY = hashMap.get("SL_QTY") == null ? "" : hashMap.get("SL_QTY").toString();
					String DLV_DT = hashMap.get("DLV_DT") == null ? "" : hashMap.get("DLV_DT").toString();

					if (DLV_DT.length() > 10) {
						DLV_DT = DLV_DT.substring(0, 10);
					}

					if (NEW_PO_FLAG.equals("N") && V_TYPE.equals("ID")) {
						cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "IM"); //V_TYPE
						cs.setString(2, V_PO_NO); //V_PO_NO
						cs.setString(3, ""); //V_PO_DT_FROM
						cs.setString(4, ""); //V_PO_DT_TO
						cs.setString(5, ""); //V_DLVY_DT_FROM
						cs.setString(6, ""); //V_DLVY_DT_TO
						cs.setString(7, ""); //V_PO_YN
						cs.setString(8, ""); //V_CHECK_AA
						cs.setString(9, ""); //V_CHECK_AU
						cs.setString(10, ""); //V_CHECK_AM
						cs.setString(11, ""); //V_CHECK_TN
						cs.setString(12, V_ITEM_CD); //V_ITEM_CD
						cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(14, V_USR_ID); //V_USR_ID
						cs.setString(15, V_M_BP_CD); //V_M_BP_CD
						cs.setString(16, ""); //V_NEW_PO_NO
						cs.setString(17, V_PO_SEQ); //V_PO_SEQ
						cs.setString(18, V_PO_DT); //V_PO_DT
						cs.setString(19, SL_QTY); //V_PO_QTY
						cs.setString(20, DLV_DT); //V_DLV_DT
						cs.setString(21, ""); //V_GROUP_TYPE_CD
						cs.setString(22, ""); //V_TEMP
						cs.setString(23, ""); //V_CHECK_NM
						cs.setString(24, ""); //V_CHECK_AB
						cs.executeQuery();

						rs = (ResultSet) cs.getObject(13);
						if (rs.next()) {
							NEW_PO_FLAG = "Y";
							NEW_MAST_PO_NO = rs.getString("NEW_PO_NO");
						}
					}

					if (!V_TYPE.equals("D") && !V_TYPE.equals("R")) {
						cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "IH"); //V_TYPE
						cs.setString(2, V_PO_NO); //V_PO_NO
						cs.setString(3, ""); //V_PO_DT_FROM
						cs.setString(4, ""); //V_PO_DT_TO
						cs.setString(5, ""); //V_DLVY_DT_FROM
						cs.setString(6, ""); //V_DLVY_DT_TO
						cs.setString(7, ""); //V_PO_YN
						cs.setString(8, ""); //V_CHECK_AA
						cs.setString(9, ""); //V_CHECK_AU
						cs.setString(10, ""); //V_CHECK_AM
						cs.setString(11, ""); //V_CHECK_TN
						cs.setString(12, V_ITEM_CD); //V_ITEM_CD
						cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(14, V_USR_ID); //V_USR_ID
						cs.setString(15, V_M_BP_CD); //V_M_BP_CD
						cs.setString(16, NEW_MAST_PO_NO); //V_NEW_PO_NO
						cs.setString(17, V_PO_SEQ); //V_PO_SEQ
						cs.setString(18, V_PO_DT); //V_PO_DT
						cs.setString(19, SL_QTY); //V_PO_QTY
						cs.setString(20, DLV_DT); //V_DLV_DT
						cs.setString(21, ""); //V_GROUP_TYPE_CD
						cs.setString(22, ""); //V_TEMP
						cs.setString(23, ""); //V_CHECK_NM
						cs.setString(24, ""); //V_CHECK_AB
						cs.executeQuery();

						rs = (ResultSet) cs.getObject(13);
						if (rs.next()) {
							NEW_PO_FLAG = "Y";
							NEW_PO_NO = rs.getString("NEW_PO_NO");
						}
					}

					cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE); //V_TYPE
					cs.setString(2, V_PO_NO); //V_PO_NO
					cs.setString(3, ""); //V_PO_DT_FROM
					cs.setString(4, ""); //V_PO_DT_TO
					cs.setString(5, ""); //V_DLVY_DT_FROM
					cs.setString(6, ""); //V_DLVY_DT_TO
					cs.setString(7, ""); //V_PO_YN
					cs.setString(8, ""); //V_CHECK_AA
					cs.setString(9, ""); //V_CHECK_AU
					cs.setString(10, ""); //V_CHECK_AM
					cs.setString(11, ""); //V_CHECK_TN
					cs.setString(12, V_ITEM_CD); //V_ITEM_CD
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_USR_ID); //V_USR_ID
					cs.setString(15, V_M_BP_CD); //V_M_BP_CD
					cs.setString(16, NEW_PO_NO); //V_NEW_PO_NO
					cs.setString(17, V_PO_SEQ); //V_PO_SEQ
					cs.setString(18, V_PO_DT); //V_PO_DT
					cs.setString(19, SL_QTY); //V_PO_QTY
					cs.setString(20, DLV_DT); //V_DLV_DT
					cs.setString(21, ""); //V_GROUP_TYPE_CD
					cs.setString(22, ""); //V_TEMP
					cs.setString(23, ""); //V_CHECK_NM
					cs.setString(24, ""); //V_CHECK_AB
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_PO_NO = jsondata.get("PO_NO") == null ? "" : jsondata.get("PO_NO").toString();
				String V_PO_SEQ = jsondata.get("PO_SEQ") == null ? "" : jsondata.get("PO_SEQ").toString();
				String V_M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String SL_QTY = jsondata.get("SL_QTY") == null ? "" : jsondata.get("SL_QTY").toString();
				String DLV_DT = jsondata.get("DLV_DT") == null ? "" : jsondata.get("DLV_DT").toString();

				if (DLV_DT.length() > 10) {
					DLV_DT = DLV_DT.substring(0, 10);
				}

				if (NEW_PO_FLAG.equals("N") && V_TYPE.equals("ID")) {
					cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "IM"); //V_TYPE
					cs.setString(2, V_PO_NO); //V_PO_NO
					cs.setString(3, ""); //V_PO_DT_FROM
					cs.setString(4, ""); //V_PO_DT_TO
					cs.setString(5, ""); //V_DLVY_DT_FROM
					cs.setString(6, ""); //V_DLVY_DT_TO
					cs.setString(7, ""); //V_PO_YN
					cs.setString(8, ""); //V_CHECK_AA
					cs.setString(9, ""); //V_CHECK_AU
					cs.setString(10, ""); //V_CHECK_AM
					cs.setString(11, ""); //V_CHECK_TN
					cs.setString(12, V_ITEM_CD); //V_ITEM_CD
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_USR_ID); //V_USR_ID
					cs.setString(15, V_M_BP_CD); //V_M_BP_CD
					cs.setString(16, ""); //V_NEW_PO_NO
					cs.setString(17, V_PO_SEQ); //V_PO_SEQ
					cs.setString(18, V_PO_DT); //V_PO_DT
					cs.setString(19, SL_QTY); //V_PO_QTY
					cs.setString(20, DLV_DT); //V_DLV_DT
					cs.setString(21, ""); //V_GROUP_TYPE_CD
					cs.setString(22, ""); //V_TEMP
					cs.setString(23, ""); //V_CHECK_NM
					cs.setString(24, ""); //V_CHECK_AB
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(13);
					if (rs.next()) {
						NEW_MAST_PO_NO = rs.getString("NEW_PO_NO");
					}
				}

				if (!V_TYPE.equals("D") && !V_TYPE.equals("R")) {
					cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "IH"); //V_TYPE
					cs.setString(2, V_PO_NO); //V_PO_NO
					cs.setString(3, ""); //V_PO_DT_FROM
					cs.setString(4, ""); //V_PO_DT_TO
					cs.setString(5, ""); //V_DLVY_DT_FROM
					cs.setString(6, ""); //V_DLVY_DT_TO
					cs.setString(7, ""); //V_PO_YN
					cs.setString(8, ""); //V_CHECK_AA
					cs.setString(9, ""); //V_CHECK_AU
					cs.setString(10, ""); //V_CHECK_AM
					cs.setString(11, ""); //V_CHECK_TN
					cs.setString(12, V_ITEM_CD); //V_ITEM_CD
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_USR_ID); //V_USR_ID
					cs.setString(15, V_M_BP_CD); //V_M_BP_CD
					cs.setString(16, NEW_MAST_PO_NO); //V_NEW_PO_NO
					cs.setString(17, V_PO_SEQ); //V_PO_SEQ
					cs.setString(18, V_PO_DT); //V_PO_DT
					cs.setString(19, SL_QTY); //V_PO_QTY
					cs.setString(20, DLV_DT); //V_DLV_DT
					cs.setString(21, ""); //V_GROUP_TYPE_CD
					cs.setString(22, ""); //V_TEMP
					cs.setString(23, ""); //V_CHECK_NM
					cs.setString(24, ""); //V_CHECK_AB
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(13);
					if (rs.next()) {
						NEW_PO_FLAG = "Y";
						NEW_PO_NO = rs.getString("NEW_PO_NO");
					}
				}

				cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE); //V_TYPE
				cs.setString(2, V_PO_NO); //V_PO_NO
				cs.setString(3, ""); //V_PO_DT_FROM
				cs.setString(4, ""); //V_PO_DT_TO
				cs.setString(5, ""); //V_DLVY_DT_FROM
				cs.setString(6, ""); //V_DLVY_DT_TO
				cs.setString(7, ""); //V_PO_YN
				cs.setString(8, ""); //V_CHECK_AA
				cs.setString(9, ""); //V_CHECK_AU
				cs.setString(10, ""); //V_CHECK_AM
				cs.setString(11, ""); //V_CHECK_TN
				cs.setString(12, V_ITEM_CD); //V_ITEM_CD
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, V_USR_ID); //V_USR_ID
				cs.setString(15, V_M_BP_CD); //V_M_BP_CD
				cs.setString(16, NEW_PO_NO); //V_NEW_PO_NO
				cs.setString(17, V_PO_SEQ); //V_PO_SEQ
				cs.setString(18, V_PO_DT); //V_PO_DT
				cs.setString(19, SL_QTY); //V_PO_QTY
				cs.setString(20, DLV_DT); //V_DLV_DT
				cs.setString(21, ""); //V_GROUP_TYPE_CD
				cs.setString(22, ""); //V_TEMP
				cs.setString(23, ""); //V_CHECK_NM
				cs.setString(24, ""); //V_CHECK_AB
				cs.executeQuery();
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
		}

		else if (V_TYPE.equals("SYNC2")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			String NEW_SO_NO = "";
			String NEW_SO_FLAG = "N";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String V_PO_NO = hashMap.get("PO_NO") == null ? "" : hashMap.get("PO_NO").toString();
					String V_PO_SEQ = hashMap.get("PO_SEQ") == null ? "" : hashMap.get("PO_SEQ").toString();
					String SL_QTY = hashMap.get("SL_QTY") == null ? "" : hashMap.get("SL_QTY").toString();
					String DLV_DT = hashMap.get("DLV_DT") == null ? "" : hashMap.get("DLV_DT").toString();

					if (NEW_SO_FLAG.equals("N") && V_TYPE.equals("SO")) {
						cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "SO_H"); //V_TYPE
						cs.setString(2, V_PO_NO); //V_PO_NO
						cs.setString(3, ""); //V_PO_DT_FROM
						cs.setString(4, ""); //V_PO_DT_TO
						cs.setString(5, ""); //V_DLVY_DT_FROM
						cs.setString(6, ""); //V_DLVY_DT_TO
						cs.setString(7, ""); //V_PO_YN
						cs.setString(8, ""); //V_CHECK_AA
						cs.setString(9, ""); //V_CHECK_AU
						cs.setString(10, ""); //V_CHECK_AM
						cs.setString(11, ""); //V_CHECK_TN
						cs.setString(12, ""); //V_ITEM_CD
						cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(14, V_USR_ID); //V_USR_ID
						cs.setString(15, ""); //V_M_BP_CD
						cs.setString(16, ""); //V_NEW_PO_NO
						cs.setString(17, V_PO_SEQ); //V_PO_SEQ
						cs.setString(18, ""); //V_PO_DT
						cs.setString(19, SL_QTY); //V_PO_QTY
						cs.setString(20, DLV_DT); //V_DLV_DT
						cs.setString(21, ""); //V_GROUP_TYPE_CD
						cs.setString(22, ""); //V_TEMP
						cs.setString(23, ""); //V_CHECK_NM
						cs.setString(24, ""); //V_CHECK_AB
						cs.executeQuery();

						rs = (ResultSet) cs.getObject(13);
						if (rs.next()) {
							NEW_SO_FLAG = "Y";
							NEW_SO_NO = rs.getString("NEW_SO_NO");
						}
					}

					cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE); //V_TYPE
					cs.setString(2, V_PO_NO); //V_PO_NO
					cs.setString(3, ""); //V_PO_DT_FROM
					cs.setString(4, ""); //V_PO_DT_TO
					cs.setString(5, ""); //V_DLVY_DT_FROM
					cs.setString(6, ""); //V_DLVY_DT_TO
					cs.setString(7, ""); //V_PO_YN
					cs.setString(8, ""); //V_CHECK_AA
					cs.setString(9, ""); //V_CHECK_AU
					cs.setString(10, ""); //V_CHECK_AM
					cs.setString(11, ""); //V_CHECK_TN
					cs.setString(12, ""); //V_ITEM_CD
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_USR_ID); //V_USR_ID
					cs.setString(15, ""); //V_M_BP_CD
					cs.setString(16, NEW_SO_NO); //V_NEW_PO_NO
					cs.setString(17, V_PO_SEQ); //V_PO_SEQ
					cs.setString(18, ""); //V_PO_DT
					cs.setString(19, SL_QTY); //V_PO_QTY
					cs.setString(20, DLV_DT); //V_DLV_DT
					cs.setString(21, ""); //V_GROUP_TYPE_CD
					cs.setString(22, ""); //V_TEMP
					cs.setString(23, ""); //V_CHECK_NM
					cs.setString(24, ""); //V_CHECK_AB
					cs.executeQuery();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_PO_NO = jsondata.get("PO_NO") == null ? "" : jsondata.get("PO_NO").toString();
				String V_PO_SEQ = jsondata.get("PO_SEQ") == null ? "" : jsondata.get("PO_SEQ").toString();
				String SL_QTY = jsondata.get("SL_QTY") == null ? "" : jsondata.get("SL_QTY").toString();
				String DLV_DT = jsondata.get("DLV_DT") == null ? "" : jsondata.get("DLV_DT").toString();

				if (NEW_SO_FLAG.equals("N") && V_TYPE.equals("SO")) {
					cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "SO_H"); //V_TYPE
					cs.setString(2, V_PO_NO); //V_PO_NO
					cs.setString(3, ""); //V_PO_DT_FROM
					cs.setString(4, ""); //V_PO_DT_TO
					cs.setString(5, ""); //V_DLVY_DT_FROM
					cs.setString(6, ""); //V_DLVY_DT_TO
					cs.setString(7, ""); //V_PO_YN
					cs.setString(8, ""); //V_CHECK_AA
					cs.setString(9, ""); //V_CHECK_AU
					cs.setString(10, ""); //V_CHECK_AM
					cs.setString(11, ""); //V_CHECK_TN
					cs.setString(12, ""); //V_ITEM_CD
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(14, V_USR_ID); //V_USR_ID
					cs.setString(15, ""); //V_M_BP_CD
					cs.setString(16, ""); //V_NEW_PO_NO
					cs.setString(17, V_PO_SEQ); //V_PO_SEQ
					cs.setString(18, ""); //V_PO_DT
					cs.setString(19, SL_QTY); //V_PO_QTY
					cs.setString(20, DLV_DT); //V_DLV_DT
					cs.setString(21, ""); //V_GROUP_TYPE_CD
					cs.setString(22, ""); //V_TEMP
					cs.setString(23, ""); //V_CHECK_NM
					cs.setString(24, ""); //V_CHECK_AB
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(13);
					if (rs.next()) {
						NEW_SO_FLAG = "Y";
						NEW_SO_NO = rs.getString("NEW_SO_NO");
					}
				}

				cs = conn.prepareCall("call USP_003_M_OC_PURCHASE_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE); //V_TYPE
				cs.setString(2, V_PO_NO); //V_PO_NO
				cs.setString(3, ""); //V_PO_DT_FROM
				cs.setString(4, ""); //V_PO_DT_TO
				cs.setString(5, ""); //V_DLVY_DT_FROM
				cs.setString(6, ""); //V_DLVY_DT_TO
				cs.setString(7, ""); //V_PO_YN
				cs.setString(8, ""); //V_CHECK_AA
				cs.setString(9, ""); //V_CHECK_AU
				cs.setString(10, ""); //V_CHECK_AM
				cs.setString(11, ""); //V_CHECK_TN
				cs.setString(12, ""); //V_ITEM_CD
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(14, V_USR_ID); //V_USR_ID
				cs.setString(15, ""); //V_M_BP_CD
				cs.setString(16, NEW_SO_NO); //V_NEW_PO_NO
				cs.setString(17, V_PO_SEQ); //V_PO_SEQ
				cs.setString(18, ""); //V_PO_DT
				cs.setString(19, SL_QTY); //V_PO_QTY
				cs.setString(20, DLV_DT); //V_DLV_DT
				cs.setString(21, ""); //V_GROUP_TYPE_CD
				cs.setString(22, ""); //V_TEMP
				cs.setString(23, ""); //V_CHECK_NM
				cs.setString(24, ""); //V_CHECK_AB
				cs.executeQuery();
			}

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SUCCESS");
			pw.flush();
			pw.close();
		}

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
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

