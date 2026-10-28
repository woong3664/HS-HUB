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
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_DR_NO = request.getParameter("V_DR_NO") == null ? "" : request.getParameter("V_DR_NO");
		String V_CUST_ORDER_NO = request.getParameter("V_CUST_ORDER_NO") == null ? "" : request.getParameter("V_CUST_ORDER_NO");
		String V_DR_DT_FROM = request.getParameter("V_DR_DT_FROM") == null ? "" : request.getParameter("V_DR_DT_FROM").substring(0, 10);
		String V_DR_DT_TO = request.getParameter("V_DR_DT_TO") == null ? "" : request.getParameter("V_DR_DT_TO").substring(0, 10);
		String V_S_BP_CD = request.getParameter("V_BP_CD_RIGHT") == null ? "" : request.getParameter("V_BP_CD_RIGHT");
		String V_S_BP_NM = request.getParameter("V_BP_NM_RIGHT") == null ? "" : request.getParameter("V_BP_NM_RIGHT");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
		String V_SL_CD = request.getParameter("V_SL_CD") == null ? "" : request.getParameter("V_SL_CD");
		if (V_SL_CD.equals("T")) {
			V_SL_CD = "";
		}
		String V_DD_NO = request.getParameter("V_DD_NO") == null ? "" : request.getParameter("V_DD_NO");

		String V_TITLE = request.getParameter("V_TITLE") == null ? "" : request.getParameter("V_TITLE");
		String V_DD_DT = request.getParameter("V_DD_DT") == null ? "" : request.getParameter("V_DD_DT").substring(0,10);
		String V_S_REQ_NO = request.getParameter("V_S_REQ_NO") == null ? "" : request.getParameter("V_S_REQ_NO");
		String V_TO_NM = request.getParameter("V_TO_NM") == null ? "" : request.getParameter("V_TO_NM");
		String V_TO_USR_NM = request.getParameter("V_TO_USR_NM") == null ? "" : request.getParameter("V_TO_USR_NM");
		String V_FROM_NM = request.getParameter("V_FROM_NM") == null ? "" : request.getParameter("V_FROM_NM");
		String V_FROM_USR_NM = request.getParameter("V_FROM_USR_NM") == null ? "" : request.getParameter("V_FROM_USR_NM");
		String V_FROM_USR_TEL = request.getParameter("V_FROM_USR_TEL") == null ? "" : request.getParameter("V_FROM_USR_TEL");
		String V_DLV_IND_NM = request.getParameter("V_DLV_IND_NM") == null ? "" : request.getParameter("V_DLV_IND_NM");
		String V_ARRV_COMP_NM = request.getParameter("V_ARRV_COMP_NM") == null ? "" : request.getParameter("V_ARRV_COMP_NM");
		String V_ARRV_COMP_ADDR = request.getParameter("V_ARRV_COMP_ADDR") == null ? "" : request.getParameter("V_ARRV_COMP_ADDR");
		String V_REQ_TEXT = request.getParameter("V_REQ_TEXT") == null ? "" : request.getParameter("V_REQ_TEXT");
		String V_TO_USR_TEL = request.getParameter("V_TO_USR_TEL") == null ? "" : request.getParameter("V_TO_USR_TEL");
		String V_VEH_INFO_REQUESTOR = request.getParameter("V_VEH_INFO_REQUESTOR") == null ? "" : request.getParameter("V_VEH_INFO_REQUESTOR");
		String V_VEH_INFO_REQUESTOR_TEL = request.getParameter("V_VEH_INFO_REQUESTOR_TEL") == null ? "" : request.getParameter("V_VEH_INFO_REQUESTOR_TEL");
		String V_DRIVER_NAME = request.getParameter("V_DRIVER_NAME") == null ? "" : request.getParameter("V_DRIVER_NAME");
		String V_DRIVER_CAR_NO = request.getParameter("V_DRIVER_CAR_NO") == null ? "" : request.getParameter("V_DRIVER_CAR_NO");
		String V_DRIVER_TEL = request.getParameter("V_DRIVER_TEL") == null ? "" : request.getParameter("V_DRIVER_TEL");
		String V_DLVY_TYPE = request.getParameter("V_DLVY_TYPE") == null ? "" : request.getParameter("V_DLVY_TYPE");
		
		String V_SO_NO = request.getParameter("V_SO_NO") == null ? "" : request.getParameter("V_SO_NO");
		String V_ORG_TYPE_RIGHT = request.getParameter("V_ORG_TYPE_RIGHT") == null ? "" : request.getParameter("V_ORG_TYPE_RIGHT").toUpperCase();
		
		String V_FIR_QTY = request.getParameter("V_FIR_QTY") == null ? "" : request.getParameter("V_FIR_QTY");
		String V_SEC_QTY = request.getParameter("V_SEC_QTY") == null ? "" : request.getParameter("V_SEC_QTY");
		
		if(V_ORG_TYPE_RIGHT.equals("T"))
			V_ORG_TYPE_RIGHT = "";

		if(V_TYPE.equals("S")){
			String V_DD_BASE_DT = request.getParameter("V_DD_BASE_DT") == null ? "" : request.getParameter("V_DD_BASE_DT");
			if(V_DD_BASE_DT.length() > 10){
				V_DD_BASE_DT = V_DD_BASE_DT.substring(0,10);
			}
			
			cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_TOT_HSPF_SELECT(?,?)");
			cs.setString(1, V_DD_BASE_DT);//V_TYPE
			cs.registerOutParameter(2, com.tmax.tibero.TbTypes.CURSOR);
			
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(2);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DD_NO", rs.getString("DD_NO"));
				subObject.put("DD_SEQ", rs.getString("DD_SEQ"));
				subObject.put("DD_DT", rs.getString("DD_DT"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("REQ_QTY", rs.getString("REQ_QTY"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("MVMT_NO", rs.getString("MVMT_NO"));
				subObject.put("SL_CD", rs.getString("SL_CD"));
				subObject.put("SL_NM", rs.getString("SL_NM"));
				subObject.put("DN_CFM_YN", rs.getString("DN_CFM_YN"));
				subObject.put("SALE_TYPE", rs.getString("DN_TYPE"));
				subObject.put("DN_CUR", rs.getString("DN_CUR"));
				subObject.put("REMARK", rs.getString("REMARK"));
				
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
		else if(V_TYPE.equals("MAIL_NEW_NO")) {
			cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_MAIL_NEW_NO(?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_USR_ID);
			cs.registerOutParameter(3, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(3);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("V_NEW_MAIL_MGM_NO", rs.getString("V_NEW_MAIL_MGM_NO"));
				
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
		else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");

			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);
				int k = 0;
				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();

					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_DD_QTY = hashMap.get("REQ_QTY") == null ? "" : hashMap.get("REQ_QTY").toString();
					String V_MVMT_NO = hashMap.get("MVMT_NO") == null ? "" : hashMap.get("MVMT_NO").toString();
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					V_SL_CD = hashMap.get("SL_CD") == null ? "" : hashMap.get("SL_CD").toString();
					String DN_TYPE = hashMap.get("SALE_TYPE") == null ? "" : hashMap.get("SALE_TYPE").toString();
					String DN_CUR = hashMap.get("DN_CUR") == null ? "" : hashMap.get("DN_CUR").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					//출고지시번호채번
					if (V_TYPE.equals("DI")) {
						if (k == 0) {
							cs = conn.prepareCall("call USP_S_DD_MAKE_HSPF2(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
							cs.setString(1, "AI");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID
							cs.setString(3, "");//V_DR_DT_FROM
							cs.setString(4, "");//V_DR_DT_TO
							cs.setString(5, "");//V_S_BP_CD
							cs.setString(6, "");//V_S_BP_NM
							cs.setString(7, "");//V_CUST_ORDER_NO
							cs.setString(8, "");//V_DR_NO
							cs.setString(9, "");//V_DR_SEQ
							cs.setString(10, "");//V_DD_DT
							cs.setString(11, "");//V_DD_NO
							cs.setString(12, "");//V_ITEM_CD
							cs.setString(13, "");//V_DR_QTY
							cs.setString(14, "");//V_TO_SL_CD
							cs.setString(15, "");//V_REMARK
							cs.setString(16, V_USR_ID);//V_USR_ID
							cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
							cs.setString(18, "");//
							cs.setString(19, "");//V_ORG_TYPE_RIGHT
							cs.setString(20, "");//V_BARCD_YN
							
							cs.executeQuery();

							rs = (ResultSet) cs.getObject(17);
							while (rs.next()) {
								V_DD_NO = rs.getString("DD_NO");
							}

							cs = conn.prepareCall("call USP_S_DN_QTY_DIREC_HDR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
							cs.setString(1, "I");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID
							cs.setString(3, V_DD_NO);//V_DD_NO
							cs.setString(4, V_DD_DT);//V_DD_DT
							cs.setString(5, V_S_REQ_NO);//V_S_REQ_NO
							cs.setString(6, V_TO_NM);//V_TO_NM
							cs.setString(7, V_TO_USR_NM);//V_TO_USR_NM
							cs.setString(8, V_FROM_NM);//V_FROM_NM
							cs.setString(9, V_FROM_USR_NM);//V_FROM_USR_NM
							cs.setString(10, V_FROM_USR_TEL);//V_FROM_USR_NM
							cs.setString(11, V_ARRV_COMP_NM);//V_ARRV_COMP_NM
							cs.setString(12, V_ARRV_COMP_ADDR);//V_ARRV_COMP_ADDR
							cs.setString(13, V_DLV_IND_NM);//V_DD_NO
							cs.setString(14, V_REQ_TEXT);//V_REQ_TEXT
							cs.setString(15, V_USR_ID);//V_USR_ID
							cs.setString(16, V_TO_USR_TEL);//V_TO_USR_TEL
							cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
							cs.setString(18, V_VEH_INFO_REQUESTOR);//
							cs.setString(19, V_VEH_INFO_REQUESTOR_TEL);//
							cs.setString(20, V_DRIVER_NAME);//
							cs.setString(21, V_DRIVER_CAR_NO);//
							cs.setString(22, V_DRIVER_TEL);//
							cs.setString(23, V_DLVY_TYPE);//
							cs.executeQuery();

							response.setContentType("text/plain; charset=UTF-8");
							PrintWriter pw = response.getWriter();
							pw.print(V_DD_NO);
							pw.flush();
							pw.close();
							
							k ++;
						}

					}
					
					cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//
					cs.setString(2, V_DD_NO);//
					cs.setString(3, V_DD_DT);//
					cs.setString(4, V_S_BP_CD);// 
					cs.setString(5, V_SL_CD);//
					cs.setString(6, V_REMARK);// 
					cs.setString(7, "");//
					cs.setString(8, V_ITEM_CD);//
					cs.setString(9, V_DD_QTY);//
					cs.setString(10, V_MVMT_NO);//
					cs.setString(11, V_USR_ID);//
					cs.setString(12, DN_TYPE);//
					cs.setString(13, DN_CUR);//
					cs.executeQuery();

					if (i == jsonAr.size() - 1) {
						response.setContentType("text/plain; charset=UTF-8");
						PrintWriter pw = response.getWriter();
						pw.print(V_DD_NO);
						pw.flush();
						pw.close();
					}
				}

			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_DD_QTY = jsondata.get("REQ_QTY") == null ? "" : jsondata.get("REQ_QTY").toString();
				String V_MVMT_NO = jsondata.get("MVMT_NO") == null ? "" : jsondata.get("MVMT_NO").toString();
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				V_SL_CD = jsondata.get("SL_CD") == null ? "" : jsondata.get("SL_CD").toString();
				String DN_TYPE = jsondata.get("SALE_TYPE") == null ? "" : jsondata.get("SALE_TYPE").toString();
				String DN_CUR = jsondata.get("DN_CUR") == null ? "" : jsondata.get("DN_CUR").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				//출고지시번호채번
				if (V_TYPE.equals("DI")) {
					cs = conn.prepareCall("call USP_S_DD_MAKE_HSPF2(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "AI");//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, "");//V_DR_DT_FROM
					cs.setString(4, "");//V_DR_DT_TO
					cs.setString(5, "");//V_S_BP_CD
					cs.setString(6, "");//V_S_BP_NM
					cs.setString(7, "");//V_CUST_ORDER_NO
					cs.setString(8, "");//V_DR_NO
					cs.setString(9, "");//V_DR_SEQ
					cs.setString(10, "");//V_DD_DT
					cs.setString(11, "");//V_DD_NO
					cs.setString(12, "");//V_ITEM_CD
					cs.setString(13, "");//V_DR_QTY
					cs.setString(14, "");//V_TO_SL_CD
					cs.setString(15, "");//V_REMARK
					cs.setString(16, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(18, "");//
					cs.setString(19, "");//V_ORG_TYPE_RIGHT
					cs.setString(20, "");//V_BARCD_YN
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(17);
					while (rs.next()) {
						V_DD_NO = rs.getString("DD_NO");
					}

					cs = conn.prepareCall("call USP_S_DN_QTY_DIREC_HDR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "I");//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, V_DD_NO);//V_DD_NO
					cs.setString(4, V_DD_DT);//V_DD_DT
					cs.setString(5, V_S_REQ_NO);//V_S_REQ_NO
					cs.setString(6, V_TO_NM);//V_TO_NM
					cs.setString(7, V_TO_USR_NM);//V_TO_USR_NM
					cs.setString(8, V_FROM_NM);//V_FROM_NM
					cs.setString(9, V_FROM_USR_NM);//V_FROM_USR_NM
					cs.setString(10, V_FROM_USR_TEL);//V_FROM_USR_TEL
					cs.setString(11, V_ARRV_COMP_NM);//V_ARRV_COMP_NM
					cs.setString(12, V_ARRV_COMP_ADDR);//V_ARRV_COMP_ADDR
					cs.setString(13, V_DLV_IND_NM);//V_DD_NO
					cs.setString(14, V_REQ_TEXT);//V_REQ_TEXT
					cs.setString(15, V_USR_ID);//V_USR_ID
					cs.setString(16, V_TO_USR_TEL);//V_TO_USR_TEL
					cs.registerOutParameter(17, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(18, V_VEH_INFO_REQUESTOR);//
					cs.setString(19, V_VEH_INFO_REQUESTOR_TEL);//
					cs.setString(20, V_DRIVER_NAME);//
					cs.setString(21, V_DRIVER_CAR_NO);//
					cs.setString(22, V_DRIVER_TEL);//
					cs.setString(23, V_DLVY_TYPE);//
					cs.executeQuery();

				}
				
				cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//
				cs.setString(2, V_DD_NO);//
				cs.setString(3, V_DD_DT);//
				cs.setString(4, V_S_BP_CD);// 
				cs.setString(5, V_SL_CD);//
				cs.setString(6, V_REMARK);// 
				cs.setString(7, "");//
				cs.setString(8, V_ITEM_CD);//
				cs.setString(9, V_DD_QTY);//
				cs.setString(10, V_MVMT_NO);//
				cs.setString(11, V_USR_ID);//
				cs.setString(12, DN_TYPE);//
				cs.setString(13, DN_CUR);//
				cs.executeQuery();

					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print(V_DD_NO);
					pw.flush();
					pw.close();

			}

		} 
		else if (V_TYPE.equals("DN") || V_TYPE.equals("QTY") || V_TYPE.equals("DEL") || V_TYPE.equals("ADD") ) {
			request.setCharacterEncoding("utf-8");

			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			String V_MAIL_MGM_NO = request.getParameter("V_MAIL_MGM_NO") == null ? "" : request.getParameter("V_MAIL_MGM_NO");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();

					String DD_NO = hashMap.get("DD_NO") == null ? "" : hashMap.get("DD_NO").toString();
					String DD_SEQ = hashMap.get("DD_SEQ") == null ? "" : hashMap.get("DD_SEQ").toString();
					String REQ_QTY = hashMap.get("REQ_QTY") == null ? "" : hashMap.get("REQ_QTY").toString();
					
					
					if(V_TYPE.equals("DN")){
						cs = conn.prepareCall("call USP_S_DN_QTY_DN_CFM(?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//
						cs.setString(2, V_TYPE);//
						cs.setString(3, DD_NO);//
						cs.setString(4, DD_SEQ);// 
						cs.setString(5, V_USR_ID);//
						cs.setString(6, V_MAIL_MGM_NO);//
						cs.executeQuery();
					}
					else if (V_TYPE.equals("QTY")){
						
						cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_CHANGE(?,?,?)");
						cs.setString(1, DD_NO);//
						cs.setString(2, DD_SEQ);// 
						cs.setString(3, REQ_QTY);//
						cs.executeQuery();
					}
					else if (V_TYPE.equals("DEL")){
						cs = conn.prepareCall("call USP_S_DD_DEL_QTY_TOT_HSPF(?,?)");
						cs.setString(1, DD_NO);//
						cs.setString(2, DD_SEQ);// 
						cs.executeQuery();
					}
					else if (V_TYPE.equals("ADD")){
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
						String V_DD_QTY = hashMap.get("REQ_QTY") == null ? "" : hashMap.get("REQ_QTY").toString();
						String V_MVMT_NO = hashMap.get("MVMT_NO") == null ? "" : hashMap.get("MVMT_NO").toString();
						V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
						V_SL_CD = hashMap.get("SL_CD") == null ? "" : hashMap.get("SL_CD").toString();
						String DN_TYPE = hashMap.get("SALE_TYPE") == null ? "" : hashMap.get("SALE_TYPE").toString();
						String DN_CUR = hashMap.get("DN_CUR") == null ? "" : hashMap.get("DN_CUR").toString();
						
						cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//
						cs.setString(2, V_DD_NO);//
						cs.setString(3, V_DD_DT);//
						cs.setString(4, V_S_BP_CD);// 
						cs.setString(5, V_SL_CD);//
						cs.setString(6, "");// 
						cs.setString(7, "");//
						cs.setString(8, V_ITEM_CD);//
						cs.setString(9, V_DD_QTY);//
						cs.setString(10, V_MVMT_NO);//
						cs.setString(11, V_USR_ID);//
						cs.setString(12, DN_TYPE);//
						cs.setString(13, DN_CUR);//
						cs.executeQuery();
					}
				}
				
				jsonObject.put("success", true);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();

			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String DD_NO = jsondata.get("DD_NO") == null ? "" : jsondata.get("DD_NO").toString();
				String DD_SEQ = jsondata.get("DD_SEQ") == null ? "" : jsondata.get("DD_SEQ").toString();
				String REQ_QTY = jsondata.get("REQ_QTY") == null ? "" : jsondata.get("REQ_QTY").toString();

				if(V_TYPE.equals("DN")){
					cs = conn.prepareCall("call USP_S_DN_QTY_DN_CFM(?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//
					cs.setString(2, V_TYPE);//
					cs.setString(3, DD_NO);//
					cs.setString(4, DD_SEQ);// 
					cs.setString(5, V_USR_ID);//
					cs.setString(6, V_MAIL_MGM_NO);//
					cs.executeQuery();
				}
				else if (V_TYPE.equals("QTY")){
					cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_CHANGE(?,?,?)");
					cs.setString(1, DD_NO);//
					cs.setString(2, DD_SEQ);// 
					cs.setString(3, REQ_QTY);//
					cs.executeQuery();
				}
				else if (V_TYPE.equals("DEL")){
					cs = conn.prepareCall("call USP_S_DD_DEL_QTY_TOT_HSPF(?,?)");
					cs.setString(1, DD_NO);//
					cs.setString(2, DD_SEQ);// 
					cs.executeQuery();
				}
				else if (V_TYPE.equals("ADD")){
					V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
					V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
					String V_DD_QTY = jsondata.get("REQ_QTY") == null ? "" : jsondata.get("REQ_QTY").toString();
					String V_MVMT_NO = jsondata.get("MVMT_NO") == null ? "" : jsondata.get("MVMT_NO").toString();
					V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
					V_SL_CD = jsondata.get("SL_CD") == null ? "" : jsondata.get("SL_CD").toString();
					String DN_TYPE = jsondata.get("SALE_TYPE") == null ? "" : jsondata.get("SALE_TYPE").toString();
					String DN_CUR = jsondata.get("DN_CUR") == null ? "" : jsondata.get("DN_CUR").toString();
					
					cs = conn.prepareCall("call USP_S_DD_MAKE_QTY_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//
					cs.setString(2, V_DD_NO);//
					cs.setString(3, V_DD_DT);//
					cs.setString(4, V_S_BP_CD);// 
					cs.setString(5, V_SL_CD);//
					cs.setString(6, "");// 
					cs.setString(7, "");//
					cs.setString(8, V_ITEM_CD);//
					cs.setString(9, V_DD_QTY);//
					cs.setString(10, V_MVMT_NO);//
					cs.setString(11, V_USR_ID);//
					cs.setString(12, DN_TYPE);//
					cs.setString(13, DN_CUR);//
					cs.executeQuery();
				}

				jsonObject.put("success", true);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();

			}

		} 
	} catch (Exception e) {
		e.printStackTrace();
		
		
		jsonObject.put("success", false);
		jsonObject.put("resultList", e.toString());

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();
		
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



