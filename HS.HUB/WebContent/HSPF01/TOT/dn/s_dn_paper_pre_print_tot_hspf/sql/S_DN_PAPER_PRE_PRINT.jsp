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
<%@page import="java.text.DateFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.util.Date"%>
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
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		
		
		if (V_TYPE.equals("REF_GR")) {
			
			String V_MVMT_DT_FR = request.getParameter("V_MVMT_DT_FR") == null ? "" : request.getParameter("V_MVMT_DT_FR");
			String V_MVMT_DT_TO = request.getParameter("V_MVMT_DT_TO") == null ? "" : request.getParameter("V_MVMT_DT_TO");
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
			
			if(V_MVMT_DT_FR.length() > 10){
				V_MVMT_DT_FR = V_MVMT_DT_FR.substring(0,10);
			}
			if(V_MVMT_DT_TO.length() > 10){
				V_MVMT_DT_TO = V_MVMT_DT_TO.substring(0,10);
			}
			
// 			System.out.println("V_MVMT_DT_FR : " + V_MVMT_DT_FR);
// 			System.out.println("V_MVMT_DT_TO : " + V_MVMT_DT_TO);
// 			System.out.println("V_ITEM_CD : " + V_ITEM_CD);
// 			System.out.println("V_ITEM_NM : " + V_ITEM_NM);
			
			cs = conn.prepareCall("call USP_003_S_DN_PAPER_PRE_PRINT_REF_GR(?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_MVMT_DT_FR);//V_MVMT_DT_FR
			cs.setString(3, V_MVMT_DT_TO);//V_MVMT_DT_TO
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM
			cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(6);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("REF_NO", rs.getString("REF_NO"));
				subObject.put("REF_SEQ", rs.getString("REF_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("QTY", rs.getString("QTY"));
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
		else if (V_TYPE.equals("REF_PO")) {
			
			String V_PO_DT_FR = request.getParameter("V_PO_DT_FR") == null ? "" : request.getParameter("V_PO_DT_FR");
			String V_PO_DT_TO = request.getParameter("V_PO_DT_TO") == null ? "" : request.getParameter("V_PO_DT_TO");
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
			String V_PO_USR_NM = request.getParameter("V_PO_USR_NM") == null ? "" : request.getParameter("V_PO_USR_NM");
			
			if(V_PO_DT_FR.length() > 10){
				V_PO_DT_FR = V_PO_DT_FR.substring(0,10);
			}
			if(V_PO_DT_TO.length() > 10){
				V_PO_DT_TO = V_PO_DT_TO.substring(0,10);
			}
			
// 			System.out.println("V_MVMT_DT_FR : " + V_MVMT_DT_FR);
// 			System.out.println("V_MVMT_DT_TO : " + V_MVMT_DT_TO);
// 			System.out.println("V_ITEM_CD : " + V_ITEM_CD);
// 			System.out.println("V_ITEM_NM : " + V_ITEM_NM);
			
			cs = conn.prepareCall("call USP_003_S_DN_PAPER_PRE_PRINT_REF_PO(?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_PO_DT_FR);//V_PO_DT_FR
			cs.setString(3, V_PO_DT_TO);//V_PO_DT_TO
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM
			cs.setString(6, V_PO_USR_NM);//V_PO_USR_NM
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(7);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("REF_NO", rs.getString("REF_NO"));
				subObject.put("REF_SEQ", rs.getString("REF_SEQ"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("M_BP_CD", rs.getString("M_BP_CD"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PO_USR_NM", rs.getString("PO_USR_NM"));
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
		else if (V_TYPE.equals("S")) {
			
			String V_DN_DT_FR = request.getParameter("V_DN_DT_FR") == null ? "" : request.getParameter("V_DN_DT_FR");
			String V_DN_DT_TO = request.getParameter("V_DN_DT_TO") == null ? "" : request.getParameter("V_DN_DT_TO");
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
			String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
			String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
			
			if(V_DN_DT_FR.length() > 10){
				V_DN_DT_FR = V_DN_DT_FR.substring(0,10);
			}
			if(V_DN_DT_TO.length() > 10){
				V_DN_DT_TO = V_DN_DT_TO.substring(0,10);
			}
			
// 			System.out.println("V_MVMT_DT_FR : " + V_MVMT_DT_FR);
// 			System.out.println("V_MVMT_DT_TO : " + V_MVMT_DT_TO);
// 			System.out.println("V_ITEM_CD : " + V_ITEM_CD);
// 			System.out.println("V_ITEM_NM : " + V_ITEM_NM);
			
			cs = conn.prepareCall("call USP_003_S_DN_PAPER_PRE_PRINT_SELECT(?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_DN_DT_FR);//V_DN_DT_FR
			cs.setString(3, V_DN_DT_TO);//V_DN_DT_TO
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM
			cs.setString(6, "");//
			cs.setString(7, V_S_BP_NM);//V_S_BP_NM
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PRINT_NO", rs.getString("PRINT_NO"));
				subObject.put("REF_NO", rs.getString("REF_NO"));
				subObject.put("REF_SEQ", rs.getString("REF_SEQ"));
				subObject.put("REF_TYPE", rs.getString("REF_TYPE"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("DN_PRICE", rs.getString("DN_PRICE"));
				subObject.put("DN_VAT_AMOUNT", rs.getString("DN_VAT_AMOUNT"));
				subObject.put("DN_AMOUNT", rs.getString("DN_AMOUNT"));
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
		
		else if (V_TYPE.equals("SYNC")) {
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
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					
					String PRINT_NO = hashMap.get("PRINT_NO") == null ? "" : hashMap.get("PRINT_NO").toString();
					String REF_NO = hashMap.get("REF_NO") == null ? "" : hashMap.get("REF_NO").toString();
					String REF_SEQ = hashMap.get("REF_SEQ") == null ? "" : hashMap.get("REF_SEQ").toString();
					String REF_TYPE = hashMap.get("REF_TYPE") == null ? "" : hashMap.get("REF_TYPE").toString();
					String DN_DT = hashMap.get("DN_DT") == null ? "" : hashMap.get("DN_DT").toString();
					String ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					String M_BP_CD = hashMap.get("M_BP_CD") == null ? "" : hashMap.get("M_BP_CD").toString();
					String DN_QTY = hashMap.get("DN_QTY") == null ? "" : hashMap.get("DN_QTY").toString();
					String DN_PRICE = hashMap.get("DN_PRICE") == null ? "" : hashMap.get("DN_PRICE").toString();
					String DN_VAT_AMOUNT = hashMap.get("DN_VAT_AMOUNT") == null ? "" : hashMap.get("DN_VAT_AMOUNT").toString();
					String DN_AMOUNT = hashMap.get("DN_AMOUNT") == null ? "" : hashMap.get("DN_AMOUNT").toString();
					String REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					
					if(DN_DT.length() > 10){
						DN_DT = DN_DT.substring(0,10);
					}
					
					cs = conn.prepareCall("call USP_003_S_DN_PAPER_PRE_PRINT_MGM(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);// 		
					cs.setString(2, V_TYPE);// 		
					cs.setString(3, PRINT_NO);// 		
					cs.setString(4, REF_NO);// 		
					cs.setString(5, REF_SEQ);// 		
					cs.setString(6, REF_TYPE);// 		
					cs.setString(7, DN_DT);// 		
					cs.setString(8, ITEM_CD);// 		
					cs.setString(9, S_BP_CD);// 		
					cs.setString(10, M_BP_CD);// 		
					cs.setString(11, DN_QTY);// 		
					cs.setString(12, DN_PRICE);// 		
					cs.setString(13, DN_VAT_AMOUNT);// 		
					cs.setString(14, DN_AMOUNT);// 		
					cs.setString(15, REMARK);// 		
					cs.setString(16, V_USR_ID);// 		
					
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
				
				String PRINT_NO = jsondata.get("PRINT_NO") == null ? "" : jsondata.get("PRINT_NO").toString();
				String REF_NO = jsondata.get("REF_NO") == null ? "" : jsondata.get("REF_NO").toString();
				String REF_SEQ = jsondata.get("REF_SEQ") == null ? "" : jsondata.get("REF_SEQ").toString();
				String REF_TYPE = jsondata.get("REF_TYPE") == null ? "" : jsondata.get("REF_TYPE").toString();
				String DN_DT = jsondata.get("DN_DT") == null ? "" : jsondata.get("DN_DT").toString();
				String ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				String M_BP_CD = jsondata.get("M_BP_CD") == null ? "" : jsondata.get("M_BP_CD").toString();
				String DN_QTY = jsondata.get("DN_QTY") == null ? "" : jsondata.get("DN_QTY").toString();
				String DN_PRICE = jsondata.get("DN_PRICE") == null ? "" : jsondata.get("DN_PRICE").toString();
				String DN_VAT_AMOUNT = jsondata.get("DN_VAT_AMOUNT") == null ? "" : jsondata.get("DN_VAT_AMOUNT").toString();
				String DN_AMOUNT = jsondata.get("DN_AMOUNT") == null ? "" : jsondata.get("DN_AMOUNT").toString();
				String REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				
				
				if(DN_DT.length() > 10){
					DN_DT = DN_DT.substring(0,10);
				}
				
				cs = conn.prepareCall("call USP_003_S_DN_PAPER_PRE_PRINT_MGM(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);// 		
				cs.setString(2, V_TYPE);// 		
				cs.setString(3, PRINT_NO);// 		
				cs.setString(4, REF_NO);// 		
				cs.setString(5, REF_SEQ);// 		
				cs.setString(6, REF_TYPE);// 		
				cs.setString(7, DN_DT);// 		
				cs.setString(8, ITEM_CD);// 		
				cs.setString(9, S_BP_CD);// 		
				cs.setString(10, M_BP_CD);// 		
				cs.setString(11, DN_QTY);// 		
				cs.setString(12, DN_PRICE);// 		
				cs.setString(13, DN_VAT_AMOUNT);// 		
				cs.setString(14, DN_AMOUNT);// 		
				cs.setString(15, REMARK);// 		
				cs.setString(16, V_USR_ID);// 		
				
				cs.executeQuery();

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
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
	}
%>


