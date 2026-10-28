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
<%@ page import="java.util.*"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String V_CUST_NO = request.getParameter("V_CUST_NO") == null ? "" : request.getParameter("V_CUST_NO").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD");
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_CUST_DT_FR = request.getParameter("V_CUST_DT_FR") == null || request.getParameter("V_CUST_DT_FR").equals("") ? "" : request.getParameter("V_CUST_DT_FR").toString().substring(0, 10);
		String V_CUST_DT_TO = request.getParameter("V_CUST_DT_TO") == null || request.getParameter("V_CUST_DT_TO").equals("") ? "" : request.getParameter("V_CUST_DT_TO").toString().substring(0, 10);
		String V_C_PRNT_YN = request.getParameter("V_C_PRNT_YN") == null ? "" : request.getParameter("V_C_PRNT_YN");
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_CUST_BF_PRNT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, V_CUST_NO);//V_CUST_NO			
			cs.setString(4, "");//V_CUST_SEQ			
			cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
			cs.setString(6, V_S_BP_NM);//V_S_BP_NM	
			cs.setString(7, V_CUST_DT_FR);//V_DLV_HOPE_DT_FR
			cs.setString(8, V_CUST_DT_TO);//V_DLV_HOPE_DT_TO
			cs.setString(9, V_C_PRNT_YN);//V_C_PRNT_YN
			cs.setString(10, "");//V_CUST_PRC
			cs.setString(11, "");//V_CUST_AMT
			cs.setString(12, "");//V_CUST_VAT
			cs.setString(13, "");//V_C_PRNT_NO
			cs.setString(14, "");//V_C_PRNT_SEQ
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("CUST_NO", rs.getString("CUST_NO"));
				subObject.put("CUST_SEQ", rs.getString("CUST_SEQ"));
				subObject.put("SO_NO", rs.getString("SO_NO"));
				subObject.put("SO_SEQ", rs.getString("SO_SEQ"));
				subObject.put("CUST_QTY", rs.getString("CUST_QTY"));
				subObject.put("DLV_HOPE_DT", rs.getString("DLV_HOPE_DT"));
				subObject.put("CUST_DT", rs.getString("CUST_DT"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("CUST_PRC", rs.getString("CUST_PRC"));
				subObject.put("CUST_AMT", rs.getString("CUST_AMT"));
				subObject.put("CUST_VAT_AMT", rs.getString("CUST_VAT_AMT"));
				subObject.put("C_PRNT_NO", rs.getString("C_PRNT_NO"));
				subObject.put("C_PRNT_SEQ", rs.getString("C_PRNT_SEQ"));
				subObject.put("C_PRNT_DT", rs.getString("C_PRNT_DT"));
				subObject.put("MAP_YN", rs.getString("MAP_YN"));
				subObject.put("CUST_TOT_AMT", Double.toString(Double.parseDouble(rs.getString("CUST_AMT")) + Double.parseDouble(rs.getString("CUST_VAT_AMT"))));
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
			
			String V_C_PRNT_NO2 = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					String V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString().toUpperCase();
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString().toUpperCase();
					V_CUST_NO = hashMap.get("CUST_NO") == null ? "" : hashMap.get("CUST_NO").toString().toUpperCase();
					String V_CUST_SEQ = hashMap.get("CUST_SEQ") == null ? "" : hashMap.get("CUST_SEQ").toString();
					String V_CUST_QTY = hashMap.get("CUST_QTY") == null ? "" : hashMap.get("CUST_QTY").toString();
					String V_C_PRNT_NO = hashMap.get("C_PRNT_NO") == null ? "" : hashMap.get("C_PRNT_NO").toString();
					String V_C_PRNT_SEQ = hashMap.get("C_PRNT_SEQ") == null ? "" : hashMap.get("C_PRNT_SEQ").toString();
					String V_CUST_PRC = hashMap.get("CUST_PRC") == null ? "" : hashMap.get("CUST_PRC").toString();
					String V_CUST_AMT = hashMap.get("CUST_AMT") == null ? "" : hashMap.get("CUST_AMT").toString();
					String V_CUST_VAT_AMT = hashMap.get("CUST_VAT_AMT") == null ? "" : hashMap.get("CUST_VAT_AMT").toString();
					
					if(V_C_PRNT_NO2.equals("") && V_TYPE.equals("I")) {
						cs = conn.prepareCall("call USP_003_S_CUST_BF_PRNT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "IF");//V_TYPE
						cs.setString(2, V_COMP_ID);//V_COMP_ID			
						cs.setString(3, V_CUST_NO);//V_CUST_NO			
						cs.setString(4, V_CUST_SEQ);//V_CUST_SEQ			
						cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
						cs.setString(6, "");//V_S_BP_NM	
						cs.setString(7, "");//V_CUST_DT_FR
						cs.setString(8, "");//V_CUST_DT_TO
						cs.setString(9, "");//V_C_PRNT_YN
						cs.setString(10, V_CUST_PRC);//V_CUST_PRC
						cs.setString(11, V_CUST_AMT);//V_CUST_AMT
						cs.setString(12, V_CUST_VAT_AMT);//V_CUST_VAT_AMT
						cs.setString(13, V_C_PRNT_NO);//V_C_PRNT_NO
						cs.setString(14, V_C_PRNT_SEQ);//V_C_PRNT_SEQ
						cs.setString(15, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(16);
						while (rs.next()) {
							V_C_PRNT_NO2 = rs.getString("C_PRNT_NO");
							//System.out.println("!!!!!!! : " + rs.getString("C_PRNT_NO"));
						}
					}
					
					if(V_TYPE.equals("I")) {
						V_C_PRNT_NO = V_C_PRNT_NO2;
						//System.out.println("!!!!!!! : " + V_C_PRNT_NO);
					}
					
					cs = conn.prepareCall("call USP_003_S_CUST_BF_PRNT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID			
					cs.setString(3, V_CUST_NO);//V_CUST_NO			
					cs.setString(4, V_CUST_SEQ);//V_CUST_SEQ			
					cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
					cs.setString(6, "");//V_S_BP_NM	
					cs.setString(7, "");//V_CUST_DT_FR
					cs.setString(8, "");//V_CUST_DT_TO
					cs.setString(9, "");//V_C_PRNT_YN
					cs.setString(10, V_CUST_PRC);//V_CUST_PRC
					cs.setString(11, V_CUST_AMT);//V_CUST_AMT
					cs.setString(12, V_CUST_VAT_AMT);//V_CUST_VAT_AMT
					cs.setString(13, V_C_PRNT_NO);//V_C_PRNT_NO
					cs.setString(14, V_C_PRNT_SEQ);//V_C_PRNT_SEQ
					cs.setString(15, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				String V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString().toUpperCase();
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString().toUpperCase();
				V_CUST_NO = jsondata.get("CUST_NO") == null ? "" : jsondata.get("CUST_NO").toString().toUpperCase();
				String V_CUST_SEQ = jsondata.get("CUST_SEQ") == null ? "" : jsondata.get("CUST_SEQ").toString();
				String V_CUST_QTY = jsondata.get("CUST_QTY") == null ? "" : jsondata.get("CUST_QTY").toString();
				String V_C_PRNT_NO = jsondata.get("C_PRNT_NO") == null ? "" : jsondata.get("C_PRNT_NO").toString();
				String V_C_PRNT_SEQ = jsondata.get("C_PRNT_SEQ") == null ? "" : jsondata.get("C_PRNT_SEQ").toString();
				String V_CUST_PRC = jsondata.get("CUST_PRC") == null ? "" : jsondata.get("CUST_PRC").toString();
				String V_CUST_AMT = jsondata.get("CUST_AMT") == null ? "" : jsondata.get("CUST_AMT").toString();
				String V_CUST_VAT_AMT = jsondata.get("CUST_VAT_AMT") == null ? "" : jsondata.get("CUST_VAT_AMT").toString();
						
				if(V_TYPE.equals("I")) {
					cs = conn.prepareCall("call USP_003_S_CUST_BF_PRNT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, "IF");//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID			
					cs.setString(3, V_CUST_NO);//V_CUST_NO			
					cs.setString(4, V_CUST_SEQ);//V_CUST_SEQ			
					cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
					cs.setString(6, "");//V_S_BP_NM	
					cs.setString(7, "");//V_CUST_DT_FR
					cs.setString(8, "");//V_CUST_DT_TO
					cs.setString(9, "");//V_C_PRNT_YN
					cs.setString(10, V_CUST_PRC);//V_CUST_PRC
					cs.setString(11, V_CUST_AMT);//V_CUST_AMT
					cs.setString(12, V_CUST_VAT_AMT);//V_CUST_VAT_AMT
					cs.setString(13, V_C_PRNT_NO);//V_C_PRNT_NO
					cs.setString(14, V_C_PRNT_SEQ);//V_C_PRNT_SEQ
					cs.setString(15, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(16);
					while (rs.next()) {
						V_C_PRNT_NO = rs.getString("C_PRNT_NO");
					}
				}
				
				cs = conn.prepareCall("call USP_003_S_CUST_BF_PRNT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID			
				cs.setString(3, V_CUST_NO);//V_CUST_NO			
				cs.setString(4, V_CUST_SEQ);//V_CUST_SEQ			
				cs.setString(5, V_S_BP_CD);//V_S_BP_CD	
				cs.setString(6, "");//V_S_BP_NM	
				cs.setString(7, "");//V_CUST_DT_FR
				cs.setString(8, "");//V_CUST_DT_TO
				cs.setString(9, "");//V_C_PRNT_YN
				cs.setString(10, V_CUST_PRC);//V_CUST_PRC
				cs.setString(11, V_CUST_AMT);//V_CUST_AMT
				cs.setString(12, V_CUST_VAT_AMT);//V_CUST_VAT_AMT
				cs.setString(13, V_C_PRNT_NO);//V_C_PRNT_NO
				cs.setString(14, V_C_PRNT_SEQ);//V_C_PRNT_SEQ
				cs.setString(15, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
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


