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
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase();

		if (V_TYPE.equals("S") || V_TYPE.equals("S_N")) {
			cs = conn.prepareCall("call USP_003_S_SO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, "");//V_SO_NO			
			cs.setString(4, "");//V_SO_SEQ
			cs.setString(5, "");//V_SO_DT	
			cs.setString(6, "");//V_S_BP_CD	
			cs.setString(7, V_S_BP_NM);//V_S_BP_NM	
			cs.setString(8, V_ITEM_CD);//V_ITEM_CD	
			cs.setString(9, "");//V_SO_QTY	
			cs.setString(10, "");//V_SO_PRC	
			cs.setString(11, "");//V_SO_AMT	
			cs.setString(12, "");//V_DLV_HOPE_DT	
			cs.setString(13, "");//V_ST_QTY	
			cs.setString(14, "");//V_DN_FT_QTY	
			cs.setString(15, "");//V_DN_AV_QTY	
			cs.setString(16, "");//V_CFM_YN	
			cs.setString(17, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(19, "");//V_CY_QTY	
			cs.setString(20, "");//V_NON_QTY	
			cs.setString(21, V_BL_DOC_NO);//V_BL_DOC_NO
			cs.setString(22, V_ITEM_NM);//V_ITEM_NM
			cs.executeQuery();
			String TestTest = "";

			rs = (ResultSet) cs.getObject(18);
			while (rs.next()) {
				subObject = new JSONObject();
				TestTest = rs.getString("CFR_REQ_YN");
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("SO_NO", rs.getString("SO_NO"));
				subObject.put("SO_DT", rs.getString("SO_DT"));
				subObject.put("ST_QTY", rs.getString("ST_QTY"));
				subObject.put("BC_GR_QTY", rs.getString("BC_GR_QTY"));
				subObject.put("DN_FT_QTY", rs.getString("DN_FT_QTY"));
				subObject.put("BC_DN_QTY", rs.getString("BC_DN_QTY"));
				subObject.put("DN_AV_QTY", rs.getString("DN_AV_QTY"));
				subObject.put("CFM_YN", rs.getString("CFM_YN"));
				subObject.put("SO_QTY", rs.getString("SO_QTY"));
				subObject.put("SO_PRC", rs.getString("SO_PRC"));
				subObject.put("SO_AMT", rs.getString("SO_AMT"));
				subObject.put("DLV_HOPE_DT", rs.getString("DLV_HOPE_DT"));
				subObject.put("NON_QTY", rs.getString("NON_QTY"));
				subObject.put("CY_QTY", rs.getString("CY_QTY"));
				subObject.put("S_UNIT", rs.getString("S_UNIT"));
				subObject.put("S_QTY", rs.getString("S_QTY"));
				subObject.put("SO_SEQ", rs.getString("SO_SEQ"));
				subObject.put("CFR_REQ_YN", rs.getString("CFR_REQ_YN"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("PT_REMARK", rs.getString("PT_REMARK"));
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
		
		if (V_TYPE.equals("POP_S")) {
			cs = conn.prepareCall("call USP_003_S_SO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, "");//V_SO_NO			
			cs.setString(4, "");//V_SO_SEQ
			cs.setString(5, "");//V_SO_DT	
			cs.setString(6, "");//V_S_BP_CD	
			cs.setString(7, V_S_BP_NM);//V_S_BP_NM	
			cs.setString(8, "");//V_ITEM_CD	
			cs.setString(9, "");//V_SO_QTY	
			cs.setString(10, "");//V_SO_PRC	
			cs.setString(11, "");//V_SO_AMT	
			cs.setString(12, "");//V_DLV_HOPE_DT	
			cs.setString(13, "");//V_ST_QTY	
			cs.setString(14, "");//V_DN_FT_QTY	
			cs.setString(15, "");//V_DN_AV_QTY	
			cs.setString(16, "");//V_CFM_YN	
			cs.setString(17, V_USR_ID);//V_USR_ID	
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(19, "");//V_CY_QTY	
			cs.setString(20, "");//V_NON_QTY	
			cs.setString(21, V_BL_DOC_NO);//V_BL_DOC_NO
			cs.setString(22, V_ITEM_NM);//V_ITEM_NM
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(18);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("ETA", rs.getString("ETA"));
				subObject.put("ETD", rs.getString("ETD"));
				subObject.put("CUR", rs.getString("CUR"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("KRW_PRICE", rs.getString("KRW_PRICE"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("M_BP_NM", rs.getString("M_BP_NM"));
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

				//ArrayList<String> cf_so_no = new ArrayList<String>();

				HashMap<String, ArrayList<String>> hope_dt = new HashMap<String, ArrayList<String>>();
				HashMap<String, ArrayList<String>> so_no = new HashMap<String, ArrayList<String>>();
				HashMap<String, ArrayList<Integer>> seq = new HashMap<String, ArrayList<Integer>>();
				HashMap<String, Integer> num = new HashMap<String, Integer>();

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
					V_S_BP_NM = hashMap.get("S_BP_NM") == null ? "" : hashMap.get("S_BP_NM").toString().toUpperCase();
					String V_SO_NO = hashMap.get("SO_NO") == null ? "" : hashMap.get("SO_NO").toString();
					String V_SO_SEQ = hashMap.get("SO_SEQ") == null ? "" : hashMap.get("SO_SEQ").toString();
					String V_SO_DT = hashMap.get("SO_DT") == null || hashMap.get("SO_DT").equals("null") ? "" : hashMap.get("SO_DT").toString().substring(0, 10);
					String V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString().toUpperCase();
					String V_SO_QTY = hashMap.get("SO_QTY") == null ? "" : hashMap.get("SO_QTY").toString();
					String V_SO_PRC = hashMap.get("SO_PRC") == null ? "" : hashMap.get("SO_PRC").toString();
					String V_SO_AMT = hashMap.get("SO_AMT") == null ? "" : hashMap.get("SO_AMT").toString();
					String V_ST_QTY = hashMap.get("ST_QTY") == null ? "" : hashMap.get("ST_QTY").toString();
					String V_DN_FT_QTY = hashMap.get("DN_FT_QTY") == null ? "" : hashMap.get("DN_FT_QTY").toString();
					String V_DN_AV_QTY = hashMap.get("DN_AV_QTY") == null ? "" : hashMap.get("DN_AV_QTY").toString();
					String V_DLV_HOPE_DT = hashMap.get("DLV_HOPE_DT") == null ? "" : hashMap.get("DLV_HOPE_DT").toString().toUpperCase().substring(0, 10);
					String V_CY_QTY = hashMap.get("CY_QTY") == null ? "" : hashMap.get("CY_QTY").toString();
					String V_NON_QTY = hashMap.get("NON_QTY") == null ? "" : hashMap.get("NON_QTY").toString();
					V_BL_DOC_NO = hashMap.get("BL_DOC_NO") == null ? "" : hashMap.get("BL_DOC_NO").toString().toUpperCase();
					
					//String V_SO_SEQ = "";

					if (!hope_dt.containsKey(V_S_BP_CD)) {
						hope_dt.put(V_S_BP_CD, new ArrayList<String>());
						seq.put(V_S_BP_CD, new ArrayList<Integer>());
						so_no.put(V_S_BP_CD, new ArrayList<String>());
					}
					if (hope_dt.get(V_S_BP_CD).contains(V_DLV_HOPE_DT)) {
						num.put(V_S_BP_CD, hope_dt.get(V_S_BP_CD).indexOf(V_DLV_HOPE_DT));
						seq.get(V_S_BP_CD).set(num.get(V_S_BP_CD), seq.get(V_S_BP_CD).get(num.get(V_S_BP_CD)) + 1);
					} else {
						hope_dt.get(V_S_BP_CD).add(0, V_DLV_HOPE_DT);
						seq.get(V_S_BP_CD).add(0, 1);
						so_no.get(V_S_BP_CD).add(0, "");
						num.put(V_S_BP_CD, hope_dt.get(V_S_BP_CD).indexOf(V_DLV_HOPE_DT));
					}

					if (V_TYPE.equals("I")) {
						V_SO_NO = so_no.get(V_S_BP_CD).get(num.get(V_S_BP_CD));
						V_SO_SEQ = Integer.toString(seq.get(V_S_BP_CD).get(num.get(V_S_BP_CD)));
					}

					cs = conn.prepareCall("call USP_003_S_SO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID			
					cs.setString(3, V_SO_NO);//V_SO_NO			
					cs.setString(4, V_SO_SEQ);//V_SO_SEQ
					cs.setString(5, V_SO_DT);//V_SO_DT	
					cs.setString(6, V_S_BP_CD);//V_S_BP_CD	
					cs.setString(7, V_S_BP_NM);//V_S_BP_NM	
					cs.setString(8, V_ITEM_CD);//V_ITEM_CD	
					cs.setString(9, V_SO_QTY);//V_SO_QTY	
					cs.setString(10, V_SO_PRC);//V_SO_PRC	
					cs.setString(11, V_SO_AMT);//V_SO_AMT	
					cs.setString(12, V_DLV_HOPE_DT);//V_DLV_HOPE_DT	
					cs.setString(13, V_ST_QTY);//V_ST_QTY	
					cs.setString(14, V_DN_FT_QTY);//V_DN_FT_QTY	
					cs.setString(15, V_DN_AV_QTY);//V_DN_AV_QTY	
					cs.setString(16, "");//V_CFM_YN	
					cs.setString(17, V_USR_ID);//V_USR_ID	
					cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(19, V_CY_QTY);//V_CY_QTY	
					cs.setString(20, V_NON_QTY);//V_NON_QTY	
					cs.setString(21, V_BL_DOC_NO);//V_BL_DOC_NO	
					cs.setString(22, V_ITEM_NM);//V_ITEM_NM	
					cs.executeQuery();

					if (V_TYPE.equals("I")) {
						rs = (ResultSet) cs.getObject(18);
						while (rs.next()) {
							if (seq.get(V_S_BP_CD).get(num.get(V_S_BP_CD)) == 1) {
								so_no.get(V_S_BP_CD).set(num.get(V_S_BP_CD), rs.getString("SO_NO"));
							}
						}
					}

					if (V_TYPE.equals("R")) {
						//if (!cf_so_no.contains(V_SO_NO)) {
							//cf_so_no.add(V_SO_NO);

							V_TYPE = "CF";
							cs = conn.prepareCall("call USP_003_SR_TO_SO_TOT_HSPF(?,?,?,?,?)");
							cs.setString(1, V_COMP_ID);//V_COMP_ID
							cs.setString(2, V_TYPE);//V_TYPE
							cs.setString(3, V_SO_NO);//V_SO_NO
							cs.setString(4, V_SO_SEQ);//V_SO_SEQ
							cs.setString(5, V_USR_ID);//V_USR_ID	
							cs.executeQuery();
						//}
					}
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
				V_S_BP_NM = jsondata.get("S_BP_NM") == null ? "" : jsondata.get("S_BP_NM").toString().toUpperCase();
				String V_SO_NO = jsondata.get("SO_NO") == null ? "" : jsondata.get("SO_NO").toString();
				String V_SO_SEQ = jsondata.get("SO_SEQ") == null ? "" : jsondata.get("SO_SEQ").toString();
				String V_SO_DT = jsondata.get("SO_DT") == null || jsondata.get("SO_DT").equals("null") ? "" : jsondata.get("SO_DT").toString().substring(0, 10);
				String V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString().toUpperCase();
				String V_SO_QTY = jsondata.get("SO_QTY") == null ? "" : jsondata.get("SO_QTY").toString();
				String V_SO_PRC = jsondata.get("SO_PRC") == null ? "" : jsondata.get("SO_PRC").toString();
				String V_SO_AMT = jsondata.get("SO_AMT") == null ? "" : jsondata.get("SO_AMT").toString();
				String V_ST_QTY = jsondata.get("ST_QTY") == null ? "" : jsondata.get("ST_QTY").toString();
				String V_DN_FT_QTY = jsondata.get("DN_FT_QTY") == null ? "" : jsondata.get("DN_FT_QTY").toString();
				String V_DN_AV_QTY = jsondata.get("DN_AV_QTY") == null ? "" : jsondata.get("DN_AV_QTY").toString();
				String V_DLV_HOPE_DT = jsondata.get("DLV_HOPE_DT") == null || jsondata.get("DLV_HOPE_DT").equals("null") ? "" : jsondata.get("DLV_HOPE_DT").toString().substring(0, 10);
				String V_CY_QTY = jsondata.get("CY_QTY") == null ? "" : jsondata.get("CY_QTY").toString();
				String V_NON_QTY = jsondata.get("NON_QTY") == null ? "" : jsondata.get("NON_QTY").toString();
				V_BL_DOC_NO = jsondata.get("BL_DOC_NO") == null ? "" : jsondata.get("BL_DOC_NO").toString().toUpperCase();

				cs = conn.prepareCall("call USP_003_S_SO_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID			
				cs.setString(3, V_SO_NO);//V_SO_NO			
				cs.setString(4, V_SO_SEQ);//V_SO_SEQ
				cs.setString(5, V_SO_DT);//V_SO_DT	
				cs.setString(6, V_S_BP_CD);//V_S_BP_CD	
				cs.setString(7, V_S_BP_NM);//V_S_BP_NM	
				cs.setString(8, V_ITEM_CD);//V_ITEM_CD	
				cs.setString(9, V_SO_QTY);//V_SO_QTY	
				cs.setString(10, V_SO_PRC);//V_SO_PRC	
				cs.setString(11, V_SO_AMT);//V_SO_AMT	
				cs.setString(12, V_DLV_HOPE_DT);//V_DLV_HOPE_DT	
				cs.setString(13, V_ST_QTY);//V_ST_QTY	
				cs.setString(14, V_DN_FT_QTY);//V_DN_FT_QTY	
				cs.setString(15, V_DN_AV_QTY);//V_DN_AV_QTY	
				cs.setString(16, "");//V_CFM_YN	
				cs.setString(17, V_USR_ID);//V_USR_ID	
				cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(19, V_CY_QTY);//V_CY_QTY	
				cs.setString(20, V_NON_QTY);//V_NON_QTY	
				cs.setString(21, V_BL_DOC_NO);//V_BL_DOC_NO	
				cs.setString(22, V_ITEM_NM);//V_ITEM_NM	
				cs.executeQuery();

				if (V_TYPE.equals("R")) {
					V_TYPE = "CF";
					cs = conn.prepareCall("call USP_003_SR_TO_SO_TOT_HSPF(?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_SO_NO);//V_SO_NO
					cs.setString(4, V_SO_SEQ);//V_SO_SEQ
					cs.setString(5, V_USR_ID);//V_USR_ID	
					cs.executeQuery();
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


