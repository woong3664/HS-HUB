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
		String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO").toUpperCase();
		String V_FR_DT = request.getParameter("V_FR_DT") == null || request.getParameter("V_FR_DT").isEmpty() ? "" : request.getParameter("V_FR_DT").toString().substring(0, 7).replaceAll("-","");;
		String V_TO_DT = request.getParameter("V_TO_DT") == null || request.getParameter("V_TO_DT").isEmpty() ? "" : request.getParameter("V_TO_DT").toString().substring(0, 7).replaceAll("-","");;
		String V_SEL_TYPE = request.getParameter("V_SEL_TYPE") == null ? "" : request.getParameter("V_SEL_TYPE").toUpperCase();
		String V_LC_REQ_NO = request.getParameter("V_LC_REQ_NO") == null ? "" : request.getParameter("V_LC_REQ_NO").toUpperCase();
		String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE").toUpperCase();

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_M_LC_AGENT_FILE_TOT_HSPF(?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_LC_REQ_NO);
			cs.setString(4, V_DOC_TYPE);
			cs.setString(5, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(6);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("TAB_NM", rs.getString("TAB_NM"));
				subObject.put("FILE_NM", rs.getString("FILE_NM"));
				subObject.put("FILE_URL", rs.getString("FILE_URL"));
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
			
			String V_BP_CD = request.getParameter("W_M_BP_CD") == null ? "" : request.getParameter("W_M_BP_CD").toUpperCase();
			String V_BP_NM = request.getParameter("W_M_BP_NM") == null ? "" : request.getParameter("W_M_BP_NM").toUpperCase();
			String V_PARAM1 = request.getParameter("V_PARAM1") == null ? "" : request.getParameter("V_PARAM1").toUpperCase();
			
			cs = conn.prepareCall("call USP_B_POPUP_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, "");//V_COMP_ID
			cs.setString(3, V_BP_CD);//V_BP_CD
			cs.setString(4, V_BP_NM);//V_BP_NM
			cs.setString(5, "");//V_ITEM_CD
			cs.setString(6, "");//V_ITEM_NM
			cs.setString(7, "");//V_DEPT_CD
			cs.setString(8, "");//V_DEPT_NM
			cs.setString(9, "");//V_DATE1
			cs.setString(10, "");//V_DATE2
			cs.setString(11, V_PARAM1);//V_PARAM1
			cs.setString(12, "");//V_PARAM2
			cs.setString(13, "");//V_PARAM3
			cs.setString(14, "");//V_PARAM4
			cs.setString(15, "");//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(16);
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
		} else if (V_TYPE.equals("SP")) {
			
			String W_PO_DT_FR = request.getParameter("W_PO_DT_FR") == null ? "" : request.getParameter("W_PO_DT_FR").substring(0, 10);
			String W_PO_DT_TO = request.getParameter("W_PO_DT_TO") == null ? "" : request.getParameter("W_PO_DT_TO").substring(0, 10);
			String W_PO_NO = request.getParameter("W_PO_NO") == null ? "" : request.getParameter("W_PO_NO").toUpperCase();
			String W_M_BP_NM = request.getParameter("W_M_BP_NM") == null ? "" : request.getParameter("W_M_BP_NM").toUpperCase();
			String W_AG_CD = request.getParameter("W_AG_CD") == null ? "" : request.getParameter("W_AG_CD").toUpperCase();

			cs = conn.prepareCall("call USP_003_M_LC_PO_REF_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, W_PO_DT_FR);//V_PO_DT_FR
			cs.setString(4, W_PO_DT_TO);//V_PO_DT_TO
			cs.setString(5, W_PO_NO);//V_PO_NO
			cs.setString(6, W_M_BP_NM);//V_M_BP_NM
// 			cs.setString(7, V_APPROV_NO);//V_APPROV_NO
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(8, W_AG_CD);//W_AG_CD
			cs.setString(9, "");//V_PARAM
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(7);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
// 				subObject.put("APPROV_NO", rs.getString("APPROV_NO"));
				subObject.put("PO_DT", rs.getString("PO_DT").substring(0, 10));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("UNIT", rs.getString("UNIT"));
// 				subObject.put("SPEC", rs.getString("SPEC"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
				subObject.put("PO_PRC", rs.getString("PO_PRC"));
				subObject.put("PO_AMT", rs.getString("PO_AMT"));
				subObject.put("PO_LOC_AMT", rs.getString("PO_LOC_AMT"));
				subObject.put("PO_USR_NM", rs.getString("PO_USR_NM"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("PAY_METH_NM", rs.getString("PAY_METH_NM"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("IN_TERMS_NM", rs.getString("IN_TERMS_NM"));
// 				subObject.put("LC_NO", rs.getString("LC_NO"));
// 				subObject.put("LC_SEQ", rs.getString("LC_SEQ"));
// 				subObject.put("HS_CD", rs.getString("HS_CD"));
				subObject.put("UNDER_TOL", rs.getString("UNDER_TOL"));
				subObject.put("OVER_TOL", rs.getString("OVER_TOL"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
// 				subObject.put("BRAND", rs.getString("BRAND"));
// 				subObject.put("ORIGIN", rs.getString("ORIGIN"));
// 				subObject.put("ORIGIN_NM", rs.getString("ORIGIN_NM"));
// 				subObject.put("PLANT_NO", rs.getString("PLANT_NO"));
// 				subObject.put("CONT_REMARK", rs.getString("CONT_REMARK"));
// 				subObject.put("CONT_MGM_NO", rs.getString("CONT_MGM_NO"));
// 				subObject.put("APPROV_NM", rs.getString("APPROV_NM"));
// 				subObject.put("APPROV_MGM_NO", rs.getString("APPROV_MGM_NO"));
// 				subObject.put("COL_NO", rs.getString("COL_NO"));
// 				subObject.put("COL_SEQ", rs.getString("COL_SEQ"));
// 				subObject.put("COL_TYPE_NM", rs.getString("COL_TYPE_NM"));
				subObject.put("LC_REMAIN_QTY", rs.getString("LC_REMAIN_QTY"));

				//20210831
				subObject.put("MAST_PO_NO", rs.getString("MAST_PO_NO"));
				subObject.put("LC_DOC_NO", rs.getString("LC_DOC_NO"));
				subObject.put("OPEN_DT", rs.getString("OPEN_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("CUR_CD", rs.getString("CUR_CD"));
				subObject.put("BANK_CD", rs.getString("BANK_CD"));
				subObject.put("LEAD_TERM_CD", rs.getString("LEAD_TERM_CD"));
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
		} else if(V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_LC_AGENT_TOT_HSPF(?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);
			cs.setString(2, V_COMP_ID);
			cs.setString(3, V_FR_DT);
			cs.setString(4, V_TO_DT);
			cs.setString(5, V_PO_NO);
			cs.setString(6, V_USR_ID);
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(8, V_SEL_TYPE);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(7);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LC_REQ_NO", rs.getString("LC_REQ_NO"));
				subObject.put("AG_CD", rs.getString("AG_CD"));
				subObject.put("AG_NM", rs.getString("AG_NM"));
				subObject.put("SHIPPER_CD", rs.getString("SHIPPER_CD"));
				subObject.put("SHIPPER", rs.getString("SHIPPER"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("CFM_PO_NO", rs.getString("CFM_PO_NO"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("CFM_YN", rs.getString("CFM_YN"));
				subObject.put("OFF_DOC", rs.getString("OFF_DOC"));
				subObject.put("LC_DOC", rs.getString("LC_DOC"));
				subObject.put("LC_NO", rs.getString("LC_NO"));
				subObject.put("LC_DOC_NO", rs.getString("LC_DOC_NO"));
				subObject.put("OPEN_DT", rs.getString("OPEN_DT"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if(V_TYPE.equals("SL")) {
			String V_LC_DT_FR = request.getParameter("V_LC_DT_FR") == null ? "" : request.getParameter("V_LC_DT_FR").toString().substring(0, 10);
			String V_LC_DT_TO = request.getParameter("V_LC_DT_TO") == null ? "" : request.getParameter("V_LC_DT_TO").toString().substring(0, 10);
			String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
			String V_LC_DOC_NO = request.getParameter("V_LC_DOC_NO") == null ? "" : request.getParameter("V_LC_DOC_NO").toUpperCase();
			String V_SO_BP_NM = request.getParameter("V_SO_BP_NM") == null ? "" : request.getParameter("V_SO_BP_NM").toUpperCase();

			cs = conn.prepareCall("call USP_003_M_LC_POPUP_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_LC_DT_FR);
			cs.setString(2, V_LC_DT_TO);
			cs.setString(3, V_LC_DOC_NO);
			cs.setString(4, V_M_BP_NM);
			cs.registerOutParameter(5, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(6, V_PO_NO);
			cs.setString(7, V_SO_BP_NM);
			cs.setString(8, "M");
			cs.setString(9, V_COMP_ID);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(5);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LC_USR_NM", rs.getString("LC_USR_NM"));
				subObject.put("LC_NO", rs.getString("LC_NO"));
				subObject.put("LC_DOC_NO", rs.getString("LC_DOC_NO"));
				subObject.put("OPEN_DT", rs.getString("OPEN_DT"));
				subObject.put("BANK_CD", rs.getString("BANK_CD"));
				subObject.put("BANK_NM", rs.getString("BANK_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("BP_NM"));
				subObject.put("PAY_METH", rs.getString("PAY_METH"));
				subObject.put("PAY_METH_NM", rs.getString("PAY_METH_NM"));
				subObject.put("IN_TERMS", rs.getString("IN_TERMS"));
				subObject.put("IN_TERMS_NM", rs.getString("IN_TERMS_NM"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("SO_BP_NM", rs.getString("SO_BP_NM"));
				jsonArray.add(subObject);

			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("RS")) {
			String V_PUR_NO = request.getParameter("V_PUR_NO") == null ? "" : request.getParameter("V_PUR_NO");
			String V_PUR_SEQ = request.getParameter("V_PUR_SEQ") == null ? "" : request.getParameter("V_PUR_SEQ");
			String V_REQ_DT_FR = request.getParameter("V_REQ_DT_FR") == null ? "" : request.getParameter("V_REQ_DT_FR").substring(0, 10);
			String V_REQ_DT_TO = request.getParameter("V_REQ_DT_TO") == null ? "" : request.getParameter("V_REQ_DT_TO").substring(0, 10);
			String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
			String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();

			cs = conn.prepareCall("call USP_M_PO_HSPF_H(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_PUR_NO);//V_PR_NO
			cs.setString(4, V_PUR_SEQ);//V_PR_SEQ
			cs.setString(5, V_REQ_DT_FR);//V_PR_DT_FR
			cs.setString(6, V_REQ_DT_TO);//V_PR_DT_FR
			cs.setString(7, V_PO_NO);//V_PO_NO
			cs.setString(8, V_M_BP_CD);//V_M_BP_CD
			cs.setString(9, V_M_BP_NM);//V_M_BP_NM
			cs.setString(10, "");//V_PO_DT
			cs.setString(11, "");//V_PO_TYPE
			cs.setString(12, "");//V_IN_TERMS
			cs.setString(13, "");//V_PAY_METH
			cs.setString(14, "");//V_CUR
			cs.setString(15, "");//V_XCHG_RATE
			cs.setString(16, "");//V_DLV_TYPE
			cs.setString(17, "");//V_REMARK
			cs.setString(18, "");//V_PO_USR_ID
			cs.setString(19, "");//V_APPROV_NO
			cs.setString(20, V_ITEM_CD);//V_ITEM_CD
			cs.setString(21, "");//PO_CFM
			cs.setString(22, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(23, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(23);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PUR_NO", rs.getString("PUR_NO"));
				subObject.put("PUR_SEQ", rs.getString("PUR_SEQ"));
				subObject.put("PUR_DT", rs.getString("PUR_DT").substring(0, 10));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("PUR_QTY", rs.getString("PUR_QTY"));
				subObject.put("PO_RM_QTY", rs.getString("PO_RM_QTY"));
				subObject.put("SO_NO", rs.getString("SO_NO"));
				subObject.put("SO_SEQ", rs.getString("SO_SEQ"));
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
		} else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			String jsonData = URLDecoder.decode(data, "UTF-8");
			String V_CFM_PO_NO = "";
			String V_LC_NO = "";
			String V_LOADING_DT = "";
			String V_REMARK = "";
			if (!V_TYPE.equals("V")) {
				if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
					JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

					for (int i = 0; i < jsonAr.size(); i++) {
						HashMap hashMap = (HashMap) jsonAr.get(i);
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						V_LC_REQ_NO = hashMap.get("LC_REQ_NO") == null ? "" : hashMap.get("LC_REQ_NO").toString();
						V_CFM_PO_NO = hashMap.get("CFM_PO_NO") == null ? "" : hashMap.get("CFM_PO_NO").toString();
						V_LC_NO = hashMap.get("LC_NO") == null ? "" : hashMap.get("LC_NO").toString();
						
						cs = conn.prepareCall("call USP_003_M_LC_AGENT_TOT_HSPF1(?,?,?,?,?,?)");
						cs.setString(1, V_TYPE);
						cs.setString(2, V_COMP_ID);
						cs.setString(3, V_LC_REQ_NO);
						cs.setString(4, V_CFM_PO_NO);
						cs.setString(5, V_LC_NO);
						cs.setString(6, V_USR_ID);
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
					V_LC_REQ_NO = jsondata.get("LC_REQ_NO") == null ? "" : jsondata.get("LC_REQ_NO").toString();
					V_CFM_PO_NO = jsondata.get("CFM_PO_NO") == null ? "" : jsondata.get("CFM_PO_NO").toString();
					V_LC_NO = jsondata.get("LC_NO") == null ? "" : jsondata.get("LC_NO").toString();
					
					cs = conn.prepareCall("call USP_003_M_LC_AGENT_TOT_HSPF1(?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);
					cs.setString(2, V_COMP_ID);
					cs.setString(3, V_LC_REQ_NO);
					cs.setString(4, V_CFM_PO_NO);
					cs.setString(5, V_LC_NO);
					cs.setString(6, V_USR_ID);
					cs.executeQuery();

					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("success");
					pw.flush();
					pw.close();
					
				}
			}
		}
	} catch (Exception e) {
		System.out.println("======M_LC_AGENT_TOT_HSPF_ERROR=====");
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

		e.printStackTrace();
	} finally {
// 		System.out.println(cs);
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


