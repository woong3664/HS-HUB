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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_FR_DT = request.getParameter("V_FR_DT") == null ? "" : request.getParameter("V_FR_DT").replace("-", "").substring(0, 8);
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").replace("-", "").substring(0, 8);
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD").toUpperCase();
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_M_BP_NM2 = request.getParameter("V_M_BP_NM2") == null ? "" : request.getParameter("V_M_BP_NM2").toUpperCase();
		String V_M_BP_CD2 = request.getParameter("V_M_BP_CD2") == null ? "" : request.getParameter("V_M_BP_CD2").toUpperCase();
		String W_M_BP_CD = request.getParameter("W_M_BP_CD") == null ? "" : request.getParameter("W_M_BP_CD").toUpperCase();
		String W_ITEM_CD = request.getParameter("W_ITEM_CD") == null ? "" : request.getParameter("W_ITEM_CD").toUpperCase();
		String W_ITEM_NM = request.getParameter("W_ITEM_NM") == null ? "" : request.getParameter("W_ITEM_NM").toUpperCase();
		String V_LC_DOC_NO = request.getParameter("V_LC_DOC_NO") == null ? "" : request.getParameter("V_LC_DOC_NO").toUpperCase();
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_DATE = request.getParameter("V_DATE") == null ? "" : request.getParameter("V_DATE").toUpperCase().substring(0, 10);
		String V_GUBUN = request.getParameter("V_GUBUN") == null ? "" : request.getParameter("V_GUBUN").toUpperCase();

		if (V_TYPE.equals("S_N")) {
			cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "S_N");//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID 		
			cs.setString(3, V_USR_ID);//V_USR_ID 		
			cs.setString(4, V_M_BP_CD);//V_M_BP_CD 
			cs.setString(5, "");//V_S_BP_CD
			cs.setString(6, V_FR_DT);//V_FR_DT          
			cs.setString(7, "");//V_MVMT_NO        
			cs.setString(8, "");//V_DC_NO                 
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(10, "");//V_ITEM_CD
			cs.setString(11, "");//V_ITEM_MN
			cs.executeQuery();

			cs.setString(1, V_TYPE);//V_TYPE
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(9);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("IV_PRC", rs.getString("IV_PRC"));
				subObject.put("AMOUNT", rs.getString("AMOUNT"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S_E")) {
			cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "S_E");//V_TYPE
			cs.setString(2, "");//V_COMP_ID 		
			cs.setString(3, "");//V_USR_ID 		
			cs.setString(4, V_M_BP_CD2);//V_M_BP_CD 
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD
			cs.setString(6, V_FR_DT);//V_FR_DT          
			cs.setString(7, "");//V_MVMT_NO        
			cs.setString(8, "");//V_DC_NO                 
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(10, "");//V_ITEM_CD
			cs.setString(11, "");//V_ITEM_MN
			cs.executeQuery();

			cs.setString(1, V_TYPE);//V_TYPE
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(9);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("IN_QTY", rs.getString("IN_QTY"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("DN_PRC", rs.getString("DN_PRC"));
				subObject.put("AMOUNT2", rs.getString("AMOUNT2"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("W_S")) {
			cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "W_S");//V_TYPE
			cs.setString(2, "");//V_COMP_ID 		
			cs.setString(3, "");//V_USR_ID 		
			cs.setString(4, W_M_BP_CD);//V_M_BP_CD 
			cs.setString(5, "");//V_S_BP_CD
			cs.setString(6, "");//V_FR_DT                    
			cs.setString(7, "");//V_MVMT_NO        
			cs.setString(8, "");//V_DC_NO                 
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(10, W_ITEM_CD);//V_ITEM_CD
			cs.setString(11, W_ITEM_NM);//V_ITEM_MN
			cs.executeQuery();

			cs.executeQuery();
			rs = (ResultSet) cs.getObject(9);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("W_S_ITEM_NM", rs.getString("W_S_ITEM_NM"));
				subObject.put("W_S_ITEM_CD", rs.getString("W_S_ITEM_CD"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("W_S2")) {
			cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "W_S2");//V_TYPE
			cs.setString(2, "");//V_COMP_ID 		
			cs.setString(3, "");//V_USR_ID 		
			cs.setString(4, W_M_BP_CD);//V_M_BP_CD 
			cs.setString(5, "");//V_S_BP_CD
			cs.setString(6, "");//V_FR_DT          
			cs.setString(7, "");//V_MVMT_NO        
			cs.setString(8, "");//V_DC_NO                 
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(10, "");//V_ITEM_CD
			cs.setString(11, "");//V_ITEM_MN
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(9);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("W_S_ITEM_CD2", rs.getString("W_S_ITEM_CD2"));
				subObject.put("W_S_ITEM_NM2", rs.getString("W_S_ITEM_NM2"));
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
			String V_DC_NO = "";
			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String W_V_TYPE = hashMap.get("W_V_TYPE") == null ? "" : hashMap.get("W_V_TYPE").toString();
					//String V_DC_NO = hashMap.get("DC_NO") == null ? "" : hashMap.get("DC_NO").toString();
					String V_MVMT_NO = hashMap.get("MVMT_NO") == null ? "" : hashMap.get("MVMT_NO").toString();
					String V_DR_SEQ = hashMap.get("DR_SEQ") == null ? "" : hashMap.get("DR_SEQ").toString();
					String V_DR_QTY = hashMap.get("DR_QTY") == null ? "" : hashMap.get("DR_QTY").toString();
					//V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					//V_FR_DT = hashMap.get("V_FR_DT") == null ? "" : hashMap.get("V_FR_DT").toString();
					String W_S_ITEM_CD = hashMap.get("W_S_ITEM_CD") == null ? "" : hashMap.get("W_S_ITEM_CD").toString();
					String W_S_ITEM_CD2 = hashMap.get("W_S_ITEM_CD2") == null ? "" : hashMap.get("W_S_ITEM_CD2").toString();
					String W_S_ITEM_NM = hashMap.get("W_S_ITEM_NM") == null ? "" : hashMap.get("W_S_ITEM_NM").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_DN_QTY = hashMap.get("DN_QTY") == null ? "" : hashMap.get("DN_QTY").toString();
				    String V_DN_PRC = hashMap.get("DN_PRC") == null ? "" : hashMap.get("DN_PRC").toString();
				    String V_AMOUNT2 = hashMap.get("AMOUNT2") == null ? "" : hashMap.get("AMOUNT2").toString();
				    String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
				    String V_IV_PRC = hashMap.get("IV_PRC") == null ? "" : hashMap.get("IV_PRC").toString();
				    String V_AMOUNT = hashMap.get("AMOUNT") == null ? "" : hashMap.get("AMOUNT").toString();					
					
					if (W_V_TYPE.equals("W_U")) {
						cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "W_U");//V_TYPE
						cs.setString(2, "");//V_COMP_ID 		
						cs.setString(3, V_USR_ID);//V_USR_ID 		
						cs.setString(4, W_M_BP_CD);//V_M_BP_CD 
						cs.setString(5, "");//V_S_BP_CD
						cs.setString(6, "");//V_FR_DT          
						cs.setString(7, "");//V_MVMT_NO        
						cs.setString(8, "");//V_DC_NO                 
						cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(10, W_S_ITEM_CD);//V_ITEM_CD
						cs.setString(11, W_S_ITEM_NM);//V_ITEM_MN
						cs.execute();
					}

					else if (W_V_TYPE.equals("W_D")) {

						cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "W_D");//V_TYPE
						cs.setString(2, "");//V_COMP_ID 		
						cs.setString(3, V_USR_ID);//V_USR_ID 		
						cs.setString(4, W_M_BP_CD);//V_M_BP_CD 
						cs.setString(5, "");//V_S_BP_CD
						cs.setString(6, "");//V_FR_DT          
						cs.setString(7, "");//V_MVMT_NO        
						cs.setString(8, "");//V_DC_NO                 
						cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(10, W_S_ITEM_CD2);//V_ITEM_CD
						cs.setString(11, "");//V_ITEM_MN
						cs.execute();
					} else if (i == 0) {
						//출고지시번호채번
						if (V_TYPE.equals("DI")) {
							cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
							cs.setString(1, "AI");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID 		
							cs.setString(3, V_USR_ID);//V_USR_ID 		
							cs.setString(4, "");//V_M_BP_CD 
							cs.setString(5, "");//V_S_BP_CD
							cs.setString(6, "");//V_FR_DT          
							cs.setString(7, "");//V_MVMT_NO        
							cs.setString(8, "");//V_DC_NO                 
							cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
							cs.setString(10, "");//V_ITEM_CD
							cs.setString(11, "");//V_ITEM_MN
							cs.executeQuery();

							rs = (ResultSet) cs.getObject(9);
							while (rs.next()) {
								subObject = new JSONObject();
								subObject.put("DC_NO2", rs.getString("DC_NO"));
								subObject.put("DC_NBO", rs.getString("DC_NO"));
     							subObject.put("DC_NO", rs.getString("DC_NO"));

								V_DC_NO = rs.getString("DC_NO");

								jsonArray.add(subObject);
							}
							jsonObject.put("success", true);
							/*
							jsonObject.put("V_DC_NO", V_DC_NO);
							jsonObject.put("resultLust", jsonArray);
							
							response.setContentType("text/plain; charset = UTF-8");
							PrintWriter pw = response.getWriter();
							pw.print(jsonObject);
							pw.flush();
							pw.close();
							*/
						}

						else if (V_TYPE.equals("RD")) {
							//재출력일 때만 DD_NO를 들고온다.
							V_DC_NO = hashMap.get("DC_NO2") == null ? "" : hashMap.get("DC_NO2").toString();
						}
						
						/*if(V_TYPE.equals("DI")){
							cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
							cs.setString(1, "U");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID 		
							cs.setString(3, V_USR_ID);//V_USR_ID 		
							cs.setString(4, "");//V_M_BP_CD 
							cs.setString(5, "");//V_S_BP_CD
							cs.setString(6, V_FR_DT);//V_FR_DT          
							cs.setString(7, "");//V_TO_DT          
							cs.setString(8, V_MVMT_NO);//V_MVMT_NO        
							cs.setString(9, V_DC_NO);//V_DC_NO                 
							cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
							cs.setString(11, "");//V_ITEM_CD
							cs.setString(12, "");//V_ITEM_MN
							cs.executeQuery();
						
						}*/
					}
					if (V_TYPE.equals("DI")) {
						if (!V_DC_NO.equals("")) {
							cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
							if(V_GUBUN.equals("IN")){
								cs.setString(1, "PRINT");//V_TYPE
								cs.setString(2, V_COMP_ID);//V_COMP_ID 		
								cs.setString(3, V_USR_ID);//V_USR_ID
								cs.setString(4, V_QTY);//V_M_BP_CD 
								cs.setString(5, V_S_BP_CD);//V_S_BP_CD
								cs.setString(6, V_IV_PRC);//V_FR_DT          
								cs.setString(7, V_GUBUN);//V_MVMT_NO        
								cs.setString(8, V_DC_NO);//V_DC_NO                 
								cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
								cs.setString(10, V_ITEM_CD);//V_ITEM_CD
								cs.setString(11, V_AMOUNT);//V_ITEM_MN
							}else{
								cs.setString(1, "PRINT");//V_TYPE
								cs.setString(2, V_COMP_ID);//V_COMP_ID 		
								cs.setString(3, V_USR_ID);//V_USR_ID
								cs.setString(4, V_DN_QTY);//V_M_BP_CD 
								cs.setString(5, V_S_BP_CD);//V_S_BP_CD
								cs.setString(6, V_DN_PRC);//V_FR_DT          
								cs.setString(7, V_GUBUN);//V_MVMT_NO        
								cs.setString(8, V_DC_NO);//V_DC_NO                 
								cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
								cs.setString(10, V_ITEM_CD);//V_ITEM_CD
								cs.setString(11, V_AMOUNT2);//V_ITEM_MN
							}

							cs.execute();
						}
					}
					if (i == (jsonAr.size()-1)){
						if (!V_DC_NO.equals("")) {
							jsonObject.put("V_DC_NO", V_DC_NO);
							jsonObject.put("resultLust", jsonArray);
							
							response.setContentType("text/plain; charset = UTF-8");
							PrintWriter pw = response.getWriter();
							pw.print(jsonObject);
							pw.flush();
							pw.close();
						}
					}

				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String W_V_TYPE = jsondata.get("W_V_TYPE") == null ? "" : jsondata.get("W_V_TYPE").toString();
				//String V_DC_NO = jsondata.get("V_DC_NO") == null ? "" : jsondata.get("V_DC_NO").toString();
				String V_MVMT_NO = jsondata.get("V_MVMT_NO") == null ? "" : jsondata.get("V_MVMT_NO").toString();
				String V_DR_SEQ = jsondata.get("V_DR_SEQ") == null ? "" : jsondata.get("V_DR_SEQ").toString();
				String V_DR_QTY = jsondata.get("V_DR_QTY") == null ? "" : jsondata.get("V_DR_QTY").toString();
				//V_S_BP_CD = jsondata.get("V_S_BP_CD") == null ? "" : jsondata.get("V_S_BP_CD").toString();
				V_FR_DT = jsondata.get("V_FR_DT") == null ? "" : jsondata.get("V_FR_DT").toString();
				V_TO_DT = jsondata.get("V_TO_DT") == null ? "" : jsondata.get("V_TO_DT").toString();
				String W_S_ITEM_CD = jsondata.get("W_S_ITEM_CD") == null ? "" : jsondata.get("W_S_ITEM_CD").toString();
				String W_S_ITEM_CD2 = jsondata.get("W_S_ITEM_CD2") == null ? "" : jsondata.get("W_S_ITEM_CD2").toString();
				String W_S_ITEM_NM = jsondata.get("W_S_ITEM_NM") == null ? "" : jsondata.get("W_S_ITEM_NM").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_DN_QTY = jsondata.get("DN_QTY") == null ? "" : jsondata.get("DN_QTY").toString();
			    String V_DN_PRC = jsondata.get("DN_PRC") == null ? "" : jsondata.get("DN_PRC").toString();
			    String V_AMOUNT2 = jsondata.get("AMOUNT2") == null ? "" : jsondata.get("AMOUNT2").toString();
			    String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
			    String V_IV_PRC = jsondata.get("IV_PRC") == null ? "" : jsondata.get("IV_PRC").toString();
			    String V_AMOUNT = jsondata.get("AMOUNT") == null ? "" : jsondata.get("AMOUNT").toString();
				
				
				if (W_V_TYPE.equals("W_U")) {
					cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "W_U");//V_TYPE
					cs.setString(2, "");//V_COMP_ID 		
					cs.setString(3, V_USR_ID);//V_USR_ID 		
					cs.setString(4, W_M_BP_CD);//V_M_BP_CD 
					cs.setString(5, "");//V_S_BP_CD
					cs.setString(6, "");//V_FR_DT          
					cs.setString(7, "");//V_MVMT_NO        
					cs.setString(8, "");//V_DC_NO                 
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(10, W_S_ITEM_CD);//V_ITEM_CD
					cs.setString(11, W_S_ITEM_NM);//V_ITEM_MN
					cs.execute();
				}

				else if (W_V_TYPE.equals("W_D")) {
					cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "W_D");//V_TYPE
					cs.setString(2, "");//V_COMP_ID 		
					cs.setString(3, V_USR_ID);//V_USR_ID 		
					cs.setString(4, W_M_BP_CD);//V_M_BP_CD 
					cs.setString(5, "");//V_S_BP_CD
					cs.setString(6, "");//V_FR_DT          
					cs.setString(7, "");//V_MVMT_NO        
					cs.setString(8, "");//V_DC_NO                 
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(10, W_S_ITEM_CD2);//V_ITEM_CD
					cs.setString(11, "");//V_ITEM_MN
					cs.execute();
				}
				if (V_TYPE.equals("DI")) {

					cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "AI");//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID 		
					cs.setString(3, V_USR_ID);//V_USR_ID 		
					cs.setString(4, "");//V_M_BP_CD 
					cs.setString(5, "");//V_S_BP_CD
					cs.setString(6, "");//V_FR_DT          
					cs.setString(7, "");//V_MVMT_NO        
					cs.setString(8, "");//V_DC_NO                 
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(10, "");//V_ITEM_CD
					cs.setString(11, "");//V_ITEM_MN
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(9);
					while (rs.next()) {
						subObject = new JSONObject();
						subObject.put("DC_NO2", rs.getString("DC_NO"));
						subObject.put("DC_NO", rs.getString("DC_NO"));
						V_DC_NO = rs.getString("DC_NO");

						jsonArray.add(subObject);
					}
					jsonObject.put("success", true);
					jsonObject.put("V_DC_NO", V_DC_NO);
					jsonObject.put("resultLust", jsonArray);

					response.setContentType("text/plain; charset = UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print(jsonObject);
					pw.flush();
					pw.close();
				}
				
				
				if (V_TYPE.equals("DI")) {
				
					if (!V_DC_NO.equals("")) {
						cs = conn.prepareCall("call USP_S_DIV_CERT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
						if(V_GUBUN.equals("IN")){
							cs.setString(1, "PRINT");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID 		
							cs.setString(3, V_USR_ID);//V_USR_ID
							cs.setString(4, V_QTY);//V_M_BP_CD 
							cs.setString(5, V_S_BP_CD);//V_S_BP_CD
							cs.setString(6, V_IV_PRC);//V_FR_DT          
							cs.setString(7, V_GUBUN);//V_MVMT_NO        
							cs.setString(8, V_DC_NO);//V_DC_NO                 
							cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
							cs.setString(10, V_ITEM_CD);//V_ITEM_CD
							cs.setString(11, V_AMOUNT);//V_ITEM_MN
						}else{
							cs.setString(1, "PRINT");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID 		
							cs.setString(3, V_USR_ID);//V_USR_ID
							cs.setString(4, V_DN_QTY);//V_M_BP_CD 
							cs.setString(5, V_S_BP_CD);//V_S_BP_CD
							cs.setString(6, V_DN_PRC);//V_FR_DT          
							cs.setString(7, V_GUBUN);//V_MVMT_NO        
							cs.setString(8, V_DC_NO);//V_DC_NO                 
							cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
							cs.setString(10, V_ITEM_CD);//V_ITEM_CD
							cs.setString(11, V_AMOUNT2);//V_ITEM_MN
						}
						cs.execute();
					}
				}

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


