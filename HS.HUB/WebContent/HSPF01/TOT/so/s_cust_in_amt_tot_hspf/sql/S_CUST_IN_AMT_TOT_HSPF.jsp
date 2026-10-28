<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Date"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ page import="java.util.*"%>
<%@page import="java.net.*"%>
<%@page import="java.io.*"%>
<%@page import="java.lang.reflect.InvocationTargetException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Properties"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.LinkOption"%>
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
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD");
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		String V_IN_DT_FR = request.getParameter("V_IN_DT_FR") == null || request.getParameter("V_IN_DT_FR").equals("") ? "" : request.getParameter("V_IN_DT_FR").toString().substring(0, 10);
		String V_IN_DT_TO = request.getParameter("V_IN_DT_TO") == null || request.getParameter("V_IN_DT_TO").equals("") ? "" : request.getParameter("V_IN_DT_TO").toString().substring(0, 10);
		String V_C_PRNT_DT_FR = request.getParameter("V_C_PRNT_DT_FR") == null || request.getParameter("V_C_PRNT_DT_FR").equals("") ? "" : request.getParameter("V_C_PRNT_DT_FR").toString().substring(0, 10);
		String V_C_PRNT_DT_TO = request.getParameter("V_C_PRNT_DT_TO") == null || request.getParameter("V_C_PRNT_DT_TO").equals("") ? "" : request.getParameter("V_C_PRNT_DT_TO").toString().substring(0, 10);
		String V_IN_BLC_YN = request.getParameter("V_IN_BLC_YN") == null ? "" : request.getParameter("V_IN_BLC_YN");
		String V_BC_NO = request.getParameter("V_BC_NO") == null ? "" : request.getParameter("V_BC_NO").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_CUST_IN_AMT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(4, V_S_BP_NM);//V_S_BP_NM			
			cs.setString(5, V_IN_DT_FR);//V_IN_DT_FR	
			cs.setString(6, V_IN_DT_TO);//V_IN_DT_TO
			cs.setString(7, V_C_PRNT_DT_FR);//V_C_PRNT_DT_FR	
			cs.setString(8, V_C_PRNT_DT_TO);//V_C_PRNT_DT_TO
			cs.setString(9, V_IN_BLC_YN);//V_IN_BLC_YN
			cs.setString(10, "");//V_BC_NO
			cs.setString(11, "");//V_IN_NO
			cs.setString(12, "");//V_C_PRNT_NO
			cs.setString(13, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(14);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("IN_DT", rs.getString("IN_DT"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("IN_AMT", rs.getString("IN_AMT"));
				subObject.put("BC_NO", rs.getString("BC_NO"));
				subObject.put("IN_NO", rs.getString("IN_NO"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("DEPT_CD", rs.getString("DEPT_CD"));
				subObject.put("DEPT_NM", rs.getString("DEPT_NM"));
				subObject.put("IN_BLC", rs.getString("IN_BLC"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("LOAD")) {
			/*애니링크 시작*/
			JSONObject anyObject = new JSONObject();
			JSONArray anyArray = new JSONArray();
			JSONObject anySubObject = new JSONObject();
			
			Date now = new Date();
	        SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
	        String formatedNow = formatter.format(now);

			URL url = null;
			url = new URL("http://123.142.124.155:8088/http/l_bic_deposit");

			URLConnection con = url.openConnection();
			con.setRequestProperty("Accept-Language", "ko-kr,ko;q=0.8,en-us;q=0.5,en;q=0.3");
			con.setDoOutput(true);
			
			//System.out.println("S_CUST_IN_AMT_TOT_HSPF : " + formatedNow);

			anySubObject.put("V_TR_DATE", formatedNow);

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

		else if (V_TYPE.equals("SD") || V_TYPE.equals("SD_N")) {
			cs = conn.prepareCall("call USP_003_S_CUST_IN_AMT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID			
			cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(4, V_S_BP_NM);//V_S_BP_NM			
			cs.setString(5, V_IN_DT_FR);//V_IN_DT_FR	
			cs.setString(6, V_IN_DT_TO);//V_IN_DT_TO
			cs.setString(7, V_C_PRNT_DT_FR);//V_C_PRNT_DT_FR	
			cs.setString(8, V_C_PRNT_DT_TO);//V_C_PRNT_DT_TO
			cs.setString(9, V_IN_BLC_YN);//V_IN_BLC_YN
			cs.setString(10, V_BC_NO);//V_BC_NO
			cs.setString(11, V_BC_NO);//V_BC_NO
			cs.setString(12, "");//V_IN_NO
			cs.setString(13, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(14);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("C_PRNT_NO", rs.getString("C_PRNT_NO"));
				subObject.put("TOT_AMT", rs.getString("TOT_AMT"));
				subObject.put("C_PRNT_DT", rs.getString("C_PRNT_DT"));
				subObject.put("S_BP_CD", rs.getString("S_BP_CD"));
				subObject.put("BC_NO", rs.getString("BC_NO"));
				subObject.put("CHECK_COL", rs.getString("CHECK_COL"));
				subObject.put("S_BP_NM", rs.getString("S_BP_NM"));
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

			String V_IN_NO2 = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					String V_C_PRNT_NO = hashMap.get("C_PRNT_NO") == null ? "" : hashMap.get("C_PRNT_NO").toString();
					//String V_BC_NO = hashMap.get("BC_NO") == null ? "" : hashMap.get("BC_NO").toString();
					V_S_BP_CD = hashMap.get("S_BP_CD") == null ? "" : hashMap.get("S_BP_CD").toString();
					V_S_BP_NM = hashMap.get("S_BP_NM") == null ? "" : hashMap.get("S_BP_NM").toString();

					String[] V_BC_NO_ARR = V_BC_NO.split(",");
					for (int k = 0; k < V_BC_NO_ARR.length; k++) {
						if (V_IN_NO2.equals("") && V_TYPE.equals("I")) {
							cs = conn.prepareCall("call USP_003_S_CUST_IN_AMT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
							cs.setString(1, "IF");//V_TYPE
							cs.setString(2, V_COMP_ID);//V_COMP_ID			
							cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
							cs.setString(4, V_S_BP_NM);//V_S_BP_NM			
							cs.setString(5, "");//V_IN_DT_FR	
							cs.setString(6, "");//V_IN_DT_TO
							cs.setString(7, "");//V_C_PRNT_DT_FR	
							cs.setString(8, "");//V_C_PRNT_DT_TO
							cs.setString(9, "");//V_IN_BLC_YN
							cs.setString(10, V_BC_NO_ARR[k]);//V_BC_NO
							cs.setString(11, "");//V_IN_NO
							cs.setString(12, V_C_PRNT_NO);//V_C_PRNT_NO
							cs.setString(13, V_USR_ID);//V_USR_ID
							cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
							cs.executeQuery();

							rs = (ResultSet) cs.getObject(14);
							while (rs.next()) {
								V_IN_NO2 = rs.getString("IN_NO");
							}
						}

						cs = conn.prepareCall("call USP_003_S_CUST_IN_AMT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_TYPE);//V_TYPE
						cs.setString(2, V_COMP_ID);//V_COMP_ID			
						cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
						cs.setString(4, V_S_BP_NM);//V_S_BP_NM			
						cs.setString(5, "");//V_IN_DT_FR	
						cs.setString(6, "");//V_IN_DT_TO
						cs.setString(7, "");//V_C_PRNT_DT_FR	
						cs.setString(8, "");//V_C_PRNT_DT_TO
						cs.setString(9, "");//V_IN_BLC_YN
						cs.setString(10, V_BC_NO_ARR[k]);//V_BC_NO
						cs.setString(11, V_IN_NO2);//V_IN_NO
						cs.setString(12, V_C_PRNT_NO);//V_C_PRNT_NO
						cs.setString(13, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
					}
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_C_PRNT_NO = jsondata.get("C_PRNT_NO") == null ? "" : jsondata.get("C_PRNT_NO").toString();
				//String V_BC_NO = jsondata.get("BC_NO") == null ? "" : jsondata.get("BC_NO").toString();
				V_S_BP_CD = jsondata.get("S_BP_CD") == null ? "" : jsondata.get("S_BP_CD").toString();
				V_S_BP_NM = jsondata.get("S_BP_NM") == null ? "" : jsondata.get("S_BP_NM").toString();

				String[] V_BC_NO_ARR = V_BC_NO.split(",");
				for (int k = 0; k < V_BC_NO_ARR.length; k++) {
					if (V_IN_NO2.equals("") && V_TYPE.equals("I")) {
						cs = conn.prepareCall("call USP_003_S_CUST_IN_AMT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, "IF");//V_TYPE
						cs.setString(2, V_COMP_ID);//V_COMP_ID			
						cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
						cs.setString(4, V_S_BP_NM);//V_S_BP_NM			
						cs.setString(5, "");//V_IN_DT_FR	
						cs.setString(6, "");//V_IN_DT_TO
						cs.setString(7, "");//V_C_PRNT_DT_FR	
						cs.setString(8, "");//V_C_PRNT_DT_TO
						cs.setString(9, "");//V_IN_BLC_YN
						cs.setString(10, V_BC_NO_ARR[k]);//V_BC_NO
						cs.setString(11, "");//V_IN_NO
						cs.setString(12, V_C_PRNT_NO);//V_C_PRNT_NO
						cs.setString(13, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();

						rs = (ResultSet) cs.getObject(14);
						while (rs.next()) {
							V_IN_NO2 = rs.getString("IN_NO");
						}
					}

					cs = conn.prepareCall("call USP_003_S_CUST_IN_AMT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID			
					cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
					cs.setString(4, V_S_BP_NM);//V_S_BP_NM			
					cs.setString(5, "");//V_IN_DT_FR	
					cs.setString(6, "");//V_IN_DT_TO
					cs.setString(7, "");//V_C_PRNT_DT_FR	
					cs.setString(8, "");//V_C_PRNT_DT_TO
					cs.setString(9, "");//V_IN_BLC_YN
					cs.setString(10, V_BC_NO_ARR[k]);//V_BC_NO
					cs.setString(11, V_IN_NO2);//V_IN_NO
					cs.setString(12, V_C_PRNT_NO);//V_C_PRNT_NO
					cs.setString(13, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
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
		if (cs2 != null) try {
			cs2.close();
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


