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
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").toUpperCase().substring(0, 10).replaceAll("-", "");
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").toUpperCase().substring(0, 10).replaceAll("-", "");
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO").toUpperCase().replaceAll("-", "");

		String V_AG_CD = request.getParameter("V_AG_CD") == null ? "" : request.getParameter("V_AG_CD").toUpperCase();
		String V_AG_NM = request.getParameter("V_AG_NM") == null ? "" : request.getParameter("V_AG_NM").toUpperCase();

		String V_BL_NO = request.getParameter("V_BL_NO") == null ? "" : request.getParameter("V_BL_NO").toUpperCase();
		String V_BL_SEQ = request.getParameter("V_BL_SEQ") == null ? "" : request.getParameter("V_BL_SEQ").toUpperCase();
		String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE").toUpperCase();

		if (V_TYPE.equals("S1")) {
			cs = conn.prepareCall("call USP_003_M_BL_AGENT_CFM_DTL_TOT_HSPF(?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BL_NO);
			cs.setString(4, V_BL_SEQ);
			cs.setString(5, V_DOC_TYPE);
			cs.setString(6, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(7, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(7);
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
		} else if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_003_M_BL_AGENT_CFM_HDR_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_FROM_DT);
			cs.setString(4, V_TO_DT);
			cs.setString(5, V_BL_DOC_NO);
			cs.setString(6, V_AG_CD);
			cs.setString(7, V_AG_NM);
			cs.setString(8, V_USR_ID);
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(10, V_BL_NO);
			cs.setString(11, V_BL_SEQ);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("BL_SEQ", rs.getString("BL_SEQ"));
				subObject.put("AG_CD", rs.getString("AG_CD"));
				subObject.put("AG_NM", rs.getString("AG_NM"));
				subObject.put("BP_CD", rs.getString("M_BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("CHARGE_YN", rs.getString("CHARGE_YN"));
				subObject.put("GL_YN", rs.getString("GL_YN"));
				subObject.put("XCH_RATE", rs.getString("XCH_RATE"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("BL_DOC", rs.getString("BL_DOC"));
				subObject.put("COA_DOC", rs.getString("COA_DOC"));
				subObject.put("ETC_DOC", rs.getString("ETC_DOC"));
				subObject.put("CNTR_SZTP", rs.getString("CNTR_SZTP"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("SS")) {

			cs = conn.prepareCall("call USP_003_M_BL_AGENT_CFM_HDR_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_FROM_DT);
			cs.setString(4, V_TO_DT);
			cs.setString(5, V_BL_DOC_NO);
			cs.setString(6, V_AG_CD);
			cs.setString(7, V_AG_NM);
			cs.setString(8, V_USR_ID);
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(10, V_BL_NO);
			cs.setString(11, V_BL_SEQ);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("TEMP_GL_NO", rs.getString("TEMP_GL_NO"));
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("BL_SEQ", rs.getString("BL_SEQ"));
				subObject.put("AG_CD", rs.getString("AG_CD"));
				subObject.put("AG_NM", rs.getString("AG_NM"));
				subObject.put("BP_CD", rs.getString("M_BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("LOADING_DT", rs.getString("LOADING_DT"));
				subObject.put("BL_DOC_NO", rs.getString("BL_DOC_NO"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("CONT_NO", rs.getString("CONT_NO"));
				subObject.put("QTY", rs.getString("QTY"));
				subObject.put("PRICE", rs.getString("PRICE"));
				subObject.put("DOC_AMT", rs.getString("DOC_AMT"));
				subObject.put("LOC_AMT", rs.getString("LOC_AMT"));
				subObject.put("CHARGE_YN", rs.getString("CHARGE_YN"));
				subObject.put("BL_DOC", rs.getString("BL_DOC"));
				subObject.put("COA_DOC", rs.getString("COA_DOC"));
				subObject.put("ETC_DOC", rs.getString("ETC_DOC"));
				subObject.put("CNTR_SZTP", rs.getString("CNTR_SZTP"));

				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("SYNC_2")) { //BL 데이터 저장

			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			String jsonData = URLDecoder.decode(data, "UTF-8");
			String V_TEMP_GL_NO = "";
			if (!V_TYPE.equals("V")) {
				if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
					JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

					for (int i = 0; i < jsonAr.size(); i++) {
						HashMap hashMap = (HashMap) jsonAr.get(i);
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						V_BL_NO = hashMap.get("BL_NO") == null ? "" : hashMap.get("BL_NO").toString();
						V_BL_SEQ = hashMap.get("BL_SEQ") == null ? "" : hashMap.get("BL_SEQ").toString();

						cs = conn.prepareCall("call USP_003_A_TEMP_BL_FR_TOT(?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID
						cs.setString(2, V_TYPE);//V_TYPE
						cs.setString(3, V_BL_NO);//V_BL_NO
						cs.setString(4, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(5, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();

						rs = (ResultSet) cs.getObject(5);

						if (rs.next()) {
							V_TEMP_GL_NO = rs.getString("V_TEMP_GL_NO");
						}

						if (V_TEMP_GL_NO.contains("M_BL")) {

							jsonObject.put("resString", "M_BL");
							response.setContentType("text/plain; charset=UTF-8");
							PrintWriter pw = response.getWriter();
							pw.print(jsonObject);
							pw.flush();
							pw.close();
						} else if (V_TEMP_GL_NO.contains("TG")) {
							/*애니링크 시작*/
							JSONObject anyObject = new JSONObject();
							JSONArray anyArray = new JSONArray();
							JSONObject anySubObject = new JSONObject();

							URL url = null;

							if (V_TYPE.equals("I")) { //확정
								url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_insert");
							} else if (V_TYPE.equals("D")) { //확정취소
								url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_cancel");
							}

							URLConnection con = url.openConnection();
							con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
							con.setDoOutput(true);

							anySubObject.put("V_TEMP_GL_NO", V_TEMP_GL_NO);
							anySubObject.put("V_USR_ID", V_USR_ID);
							anySubObject.put("V_DB_ID", "sa");
							anySubObject.put("V_DB_PW", "hsnadmin");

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
						}
					}
				} else {
					JSONParser parser = new JSONParser();
					Object obj = parser.parse(jsonData);
					JSONObject jsondata = (JSONObject) obj;

					V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
					V_BL_NO = jsondata.get("BL_NO") == null ? "" : jsondata.get("BL_NO").toString();
					V_BL_SEQ = jsondata.get("BL_SEQ") == null ? "" : jsondata.get("BL_SEQ").toString();

					cs = conn.prepareCall("call USP_003_A_TEMP_BL_FR_TOT(?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BL_NO);//V_BL_NO
					cs.setString(4, V_USR_ID);//V_BL_SEQ
					cs.registerOutParameter(5, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

					rs = (ResultSet) cs.getObject(5);

					if (rs.next()) {
						V_TEMP_GL_NO = rs.getString("V_TEMP_GL_NO");
					}

					if (V_TEMP_GL_NO.contains("M_BL")) {

						jsonObject.put("resString", "M_BL");
						response.setContentType("text/plain; charset=UTF-8");
						PrintWriter pw = response.getWriter();
						pw.print(jsonObject);
						pw.flush();
						pw.close();
					} else if (V_TEMP_GL_NO.contains("TG")) {
						/*애니링크 시작*/
						JSONObject anyObject = new JSONObject();
						JSONArray anyArray = new JSONArray();
						JSONObject anySubObject = new JSONObject();

						URL url = null;

						if (V_TYPE.equals("I")) { //확정
							url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_insert");
						} else if (V_TYPE.equals("D")) { //확정취소
							url = new URL("http://123.142.124.155:8088/http/hspf_erp_temp_gl_cancel");
						}

						URLConnection con = url.openConnection();
						con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
						con.setDoOutput(true);

						anySubObject.put("V_TEMP_GL_NO", V_TEMP_GL_NO);
						anySubObject.put("V_USR_ID", V_USR_ID);
						anySubObject.put("V_DB_ID", "sa");
						anySubObject.put("V_DB_PW", "hsnadmin");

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
					}
				}
			}
		} else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };
			String data = request.getParameter("data");
			String jsonData = URLDecoder.decode(data, "UTF-8");
			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_BL_NO = hashMap.get("BL_NO") == null ? "" : hashMap.get("BL_NO").toString();
					V_BL_SEQ = hashMap.get("BL_SEQ") == null ? "" : hashMap.get("BL_SEQ").toString();

					cs = conn.prepareCall("call USP_003_M_BL_AGENT_CFM_HDR_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);
					cs.setString(2, V_TYPE);
					cs.setString(3, V_FROM_DT);
					cs.setString(4, V_TO_DT);
					cs.setString(5, V_BL_DOC_NO);
					cs.setString(6, V_AG_CD);
					cs.setString(7, V_AG_NM);
					cs.setString(8, V_USR_ID);
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(10, V_BL_NO);
					cs.setString(11, V_BL_SEQ);
					cs.executeQuery();
				}
				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BL_NO = jsondata.get("BL_NO") == null ? "" : jsondata.get("BL_NO").toString();
				V_BL_SEQ = jsondata.get("BL_SEQ") == null ? "" : jsondata.get("BL_SEQ").toString();

				cs = conn.prepareCall("call USP_003_M_BL_AGENT_CFM_HDR_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);
				cs.setString(2, V_TYPE);
				cs.setString(3, V_FROM_DT);
				cs.setString(4, V_TO_DT);
				cs.setString(5, V_BL_DOC_NO);
				cs.setString(6, V_AG_CD);
				cs.setString(7, V_AG_NM);
				cs.setString(8, V_USR_ID);
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(10, V_BL_NO);
				cs.setString(11, V_BL_SEQ);
				cs.executeQuery();

				jsonObject.put("success", true);
				jsonObject.put("resultList", jsonArray);

				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print(jsonObject);
				pw.flush();
				pw.close();
			}
		} else if (V_TYPE.equals("SYNC_1")) { //BL 데이터 저장
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (!V_TYPE.equals("V")) {
				if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
					JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

					for (int i = 0; i < jsonAr.size(); i++) {
						HashMap hashMap = (HashMap) jsonAr.get(i);
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						V_BL_NO = hashMap.get("BL_NO") == null ? "" : hashMap.get("BL_NO").toString();
						V_BL_SEQ = hashMap.get("BL_SEQ") == null ? "" : hashMap.get("BL_SEQ").toString();
						String V_CNTR_SZTP = hashMap.get("CNTR_SZTP") == null ? "" : hashMap.get("CNTR_SZTP").toString();
						String V_CONT_NO = hashMap.get("CONT_NO") == null ? "" : hashMap.get("CONT_NO").toString();
						String V_QTY = hashMap.get("QTY") == null ? "" : hashMap.get("QTY").toString();
						String V_PRICE = hashMap.get("PRICE") == null ? "" : hashMap.get("PRICE").toString();
						String V_DOC_AMT = hashMap.get("DOC_AMT") == null ? "" : hashMap.get("DOC_AMT").toString();
						String V_LOC_AMT = hashMap.get("LOC_AMT") == null ? "" : hashMap.get("LOC_AMT").toString();

						double a = Math.round(Double.parseDouble(V_DOC_AMT) * 10000) / 10000.0;
						V_DOC_AMT = a + "";
						String V_PO_NO = hashMap.get("PO_NO") == null ? "" : hashMap.get("PO_NO").toString();
						String V_PO_SEQ = hashMap.get("PO_SEQ") == null ? "" : hashMap.get("PO_SEQ").toString();

						cs = conn.prepareCall("call USP_003_M_BL_AGENT_DTL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID
						cs.setString(2, V_TYPE);//V_TYPE
						cs.setString(3, V_BL_NO);//V_BL_NO
						cs.setString(4, V_BL_SEQ);//V_BL_SEQ
						cs.setString(5, "");//V_ITEM_CD
						cs.setString(6, V_QTY);//V_QTY
						cs.setString(7, V_PRICE);//V_PRICE
						cs.setString(8, V_DOC_AMT);//V_DOC_AMT
						cs.setString(9, V_LOC_AMT);//V_LOC_AMT
						cs.setString(10, V_PO_NO);//V_PO_NO
						cs.setString(11, V_PO_SEQ);//V_PO_SEQ
						cs.setString(12, V_CONT_NO);//V_CONT_NO
						cs.setString(13, "");//V_CONT_QTY
						cs.setString(14, "");//V_BOX_QTY
						cs.setString(15, "");//V_CUR
						cs.setString(16, "");//V_FORWARD_XCH_AMT
						cs.setString(17, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(19, "");//V_LC_NO
						cs.setString(20, "");//V_LC_SEQ
						cs.setString(21, V_CNTR_SZTP);//V_CNTR_SZTP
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
					V_BL_NO = jsondata.get("BL_NO") == null ? "" : jsondata.get("BL_NO").toString();
					V_BL_SEQ = jsondata.get("BL_SEQ") == null ? "" : jsondata.get("BL_SEQ").toString();
					String V_CNTR_SZTP = jsondata.get("CNTR_SZTP") == null ? "" : jsondata.get("CNTR_SZTP").toString();
					String V_CONT_NO = jsondata.get("CONT_NO") == null ? "" : jsondata.get("CONT_NO").toString();
					String V_QTY = jsondata.get("QTY") == null ? "" : jsondata.get("QTY").toString();
					String V_PRICE = jsondata.get("PRICE") == null ? "" : jsondata.get("PRICE").toString();
					String V_DOC_AMT = jsondata.get("DOC_AMT") == null ? "" : jsondata.get("DOC_AMT").toString();
					String V_LOC_AMT = jsondata.get("LOC_AMT") == null ? "" : jsondata.get("LOC_AMT").toString();

					double a = Math.round(Double.parseDouble(V_DOC_AMT) * 10000) / 10000.0;
					V_DOC_AMT = a + "";
					String V_PO_NO = jsondata.get("PO_NO") == null ? "" : jsondata.get("PO_NO").toString();
					String V_PO_SEQ = jsondata.get("PO_SEQ") == null ? "" : jsondata.get("PO_SEQ").toString();

					cs = conn.prepareCall("call USP_003_M_BL_AGENT_DTL_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BL_NO);//V_BL_NO
					cs.setString(4, V_BL_SEQ);//V_BL_SEQ
					cs.setString(5, "");//V_ITEM_CD
					cs.setString(6, V_QTY);//V_QTY
					cs.setString(7, V_PRICE);//V_PRICE
					cs.setString(8, V_DOC_AMT);//V_DOC_AMT
					cs.setString(9, V_LOC_AMT);//V_LOC_AMT
					cs.setString(10, V_PO_NO);//V_PO_NO
					cs.setString(11, V_PO_SEQ);//V_PO_SEQ
					cs.setString(12, V_CONT_NO);//V_CONT_NO
					cs.setString(13, "");//V_CONT_QTY
					cs.setString(14, "");//V_BOX_QTY
					cs.setString(15, "");//V_CUR
					cs.setString(16, "");//V_FORWARD_XCH_AMT
					cs.setString(17, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(19, "");//V_LC_NO
					cs.setString(20, "");//V_LC_SEQ
					cs.setString(21, V_CNTR_SZTP);//V_CNTR_SZTP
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
		System.out.println("======M_BL_AGENT_TOT_HSPF_ERROR=====");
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


