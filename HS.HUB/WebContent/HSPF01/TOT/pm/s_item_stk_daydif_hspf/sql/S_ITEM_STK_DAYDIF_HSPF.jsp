<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.lang.Math"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>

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
		String V_DATE = request.getParameter("V_DATE") == null ? "" : request.getParameter("V_DATE").replace("-", "").substring(0, 6);
		if (!V_DATE.equals("") && V_TYPE.equals("S2")) {
			V_DATE = V_DATE.substring(0, 4);
		}
		String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").replace("-", "").substring(0, 6);
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").replace("-", "").substring(0, 6);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_CGP_NM = request.getParameter("V_CGP_NM") == null ? "" : request.getParameter("V_CGP_NM").toUpperCase();
		String V_IV_TYPE = (request.getParameter("V_IV_TYPE") == null || request.getParameter("V_IV_TYPE").equals("T")) ? "" : request.getParameter("V_IV_TYPE").toUpperCase();
		String V_GROUP_TYPE_CD = (request.getParameter("V_GROUP_TYPE_CD") == null || request.getParameter("V_GROUP_TYPE_CD").equals("T"))  ? "" : request.getParameter("V_GROUP_TYPE_CD").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			
			int year = Integer.parseInt(V_DATE.substring(0, 4)); // 계산할 년도
	        int month = Integer.parseInt(V_DATE.substring(4)); // 계산할 월

	        LocalDate date = LocalDate.of(year, 1, 1); // 해당 년도 1월 1일로 초기화

	        int days = 0;
	        for (int i = 1; i <= month; i++) {
	            days += date.withMonth(i).lengthOfMonth(); // 해당 월의 일수를 더함
	        }
			
			cs = conn.prepareCall("call USP_003_S_ITEM_STK_DAYDIF_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DATE);//V_DATE
			cs.setString(4, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(5, V_ITEM_NM);//V_ITEM_NM 
			cs.setString(6, V_CGP_NM);//V_CGP_NM
			cs.setString(7, V_IV_TYPE);//V_IV_TYPE
			cs.setString(8, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
			cs.setString(9, "");//V_PARAM1
			cs.setString(10, "");//V_PARAM2
			cs.setString(11, V_USR_ID);//V_USR_ID 		
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(12);
			
			String iv_type = "";
			String item_type = "";
			long sum_bill_qty = 0;
			long sum_bill_amt = 0;
			long sum_stock_qty = 0;
			long sum_stock_amt = 0;
			long sum_non_qty = 0;
			long sum_non_amt = 0;
			long sum_tot_qty = 0;
			long sum_tot_amt = 0;
			long sum_avg_bill_amt = 0;
			//long sum_rt_due_dt = 0;
			long sum_rt_due_amt = 0;
			long count = 0;
			
			long sum_bill_qty1 = 0;
			long sum_bill_amt1 = 0;
			long sum_stock_qty1 = 0;
			long sum_stock_amt1 = 0;
			long sum_non_qty1 = 0;
			long sum_non_amt1 = 0;
			long sum_tot_qty1 = 0;
			long sum_tot_amt1 = 0;
			long sum_avg_bill_amt1 = 0;
			//long sum_rt_due_dt1 = 0;
			long sum_rt_due_amt1 = 0;
			long count1 = 0;
			
			while (rs.next()) {
				if(iv_type.equals("")) {
					iv_type = rs.getString("IV_TYPE");
					item_type = rs.getString("ITEM_TYPE");
				}
				if(!item_type.equals(rs.getString("ITEM_TYPE"))) {
					subObject = new JSONObject();
					subObject.put("CGP_NM", "");
					subObject.put("IV_TYPE", iv_type);
					subObject.put("ITEM_TYPE", item_type);
					subObject.put("ITEM_CD", "");
					subObject.put("ITEM_NM", "소계");
					subObject.put("BILL_PRC", "");
					subObject.put("BILL_QTY", Long.toString(sum_bill_qty));
					subObject.put("BILL_AMT", Long.toString(sum_bill_amt));
					subObject.put("STOCK_PRC", "");
					subObject.put("STOCK_QTY", Long.toString(sum_stock_qty));
					subObject.put("STOCK_AMT", Long.toString(sum_stock_amt));
					subObject.put("NON_QTY", Long.toString(sum_non_qty));
					subObject.put("NON_AMT", Long.toString(sum_non_amt));
					subObject.put("TOT_QTY", Long.toString(sum_tot_qty));
					subObject.put("TOT_AMT", Long.toString(sum_tot_amt));
					
					subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt));
					
					if (sum_avg_bill_amt > 0) {
						subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
						subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
						//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days) - Math.round((double)sum_rt_due_dt/(double)count)));
					} else {
						subObject.put("ST_DUE_DT", "0");
						subObject.put("RT_DUE_DT", "0");
						//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt/(double)count)));
					}
					subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt));														
					jsonArray.add(subObject);
					
					item_type = rs.getString("ITEM_TYPE");
					sum_bill_qty = 0;
					sum_bill_amt = 0;
					sum_stock_qty = 0;
					sum_stock_amt = 0;
					sum_non_qty = 0;
					sum_non_amt = 0;
					sum_tot_qty = 0;
					sum_tot_amt = 0;
					sum_avg_bill_amt = 0;
					//sum_rt_due_dt = 0;
					sum_rt_due_amt = 0;
					count = 0;
				}
				if (!iv_type.equals(rs.getString("IV_TYPE"))) {
					subObject = new JSONObject();
					subObject.put("CGP_NM", "");
					subObject.put("IV_TYPE", iv_type);
					subObject.put("ITEM_TYPE", "");
					subObject.put("ITEM_CD", "");
					subObject.put("ITEM_NM", "소계");
					subObject.put("BILL_PRC", "");
					subObject.put("BILL_QTY", Long.toString(sum_bill_qty1));
					subObject.put("BILL_AMT", Long.toString(sum_bill_amt1));
					subObject.put("STOCK_PRC", "");
					subObject.put("STOCK_QTY", Long.toString(sum_stock_qty1));
					subObject.put("STOCK_AMT", Long.toString(sum_stock_amt1));
					subObject.put("NON_QTY", Long.toString(sum_non_qty1));
					subObject.put("NON_AMT", Long.toString(sum_non_amt1));
					subObject.put("TOT_QTY", Long.toString(sum_tot_qty1));
					subObject.put("TOT_AMT", Long.toString(sum_tot_amt1));	
					
					subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt1));
					
					if (sum_avg_bill_amt1 > 0) {
						subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt1/(double)sum_avg_bill_amt1*(double)days*10)/10.0));
						subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt1/(double)sum_avg_bill_amt1*(double)days*10)/10.0));
						//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt1/(double)sum_avg_bill_amt1*(double)days) - Math.round((double)sum_rt_due_dt1/(double)count1)));
					} else {
						subObject.put("ST_DUE_DT", "0");
						subObject.put("RT_DUE_DT", "0");
						//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt1/(double)count1)));
					}
					subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt1));														
					jsonArray.add(subObject);
					
					iv_type = rs.getString("IV_TYPE");
					sum_bill_qty1 = 0;
					sum_bill_amt1 = 0;
					sum_stock_qty1 = 0;
					sum_stock_amt1 = 0;
					sum_non_qty1 = 0;
					sum_non_amt1 = 0;
					sum_tot_qty1 = 0;
					sum_tot_amt1 = 0;
					sum_avg_bill_amt1 = 0;
					//sum_rt_due_dt1 = 0;
					sum_rt_due_amt1 = 0;
					count1 = 0;
				}
				
				subObject = new JSONObject();
				subObject.put("CGP_NM", rs.getString("CGP_NM"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("BILL_PRC", rs.getString("BILL_PRC"));
				subObject.put("BILL_QTY", rs.getString("BILL_QTY"));
				subObject.put("BILL_AMT", rs.getString("BILL_AMT"));
				subObject.put("STOCK_PRC", rs.getString("STOCK_PRC"));
				subObject.put("STOCK_QTY", rs.getString("STOCK_QTY"));
				subObject.put("STOCK_AMT", rs.getString("STOCK_AMT"));
				subObject.put("NON_QTY", rs.getString("NON_QTY"));
				subObject.put("NON_AMT", rs.getString("NON_AMT"));
				subObject.put("TOT_QTY", rs.getString("TOT_QTY"));
				subObject.put("TOT_AMT", rs.getString("TOT_AMT"));														
				subObject.put("ST_DUE_DT", rs.getString("ST_DUE_DT"));														
				subObject.put("RT_DUE_DT", rs.getString("RT_DUE_DT"));														
				subObject.put("RT_DUE_AMT", rs.getString("RT_DUE_AMT"));														
				//subObject.put("TG_DUE_RATE", rs.getString("TG_DUE_RATE"));														
				subObject.put("AVG_BILL_AMT", rs.getString("AVG_BILL_AMT"));														
				jsonArray.add(subObject);
				
				sum_bill_qty += Long.parseLong(rs.getString("BILL_QTY"));
				sum_bill_amt += Long.parseLong(rs.getString("BILL_AMT"));
				sum_stock_qty += Long.parseLong(rs.getString("STOCK_QTY"));
				sum_stock_amt += Long.parseLong(rs.getString("STOCK_AMT"));
				sum_non_qty += Long.parseLong(rs.getString("NON_QTY"));
				sum_non_amt += Long.parseLong(rs.getString("NON_AMT"));
				sum_tot_qty += Long.parseLong(rs.getString("TOT_QTY"));
				sum_tot_amt += Long.parseLong(rs.getString("TOT_AMT"));
				sum_avg_bill_amt += Long.parseLong(rs.getString("AVG_BILL_AMT"));
				//sum_rt_due_dt += Long.parseLong(rs.getString("RT_DUE_DT"));
				sum_rt_due_amt += Long.parseLong(rs.getString("RT_DUE_AMT"));
				count++;
				
				sum_bill_qty1 += Long.parseLong(rs.getString("BILL_QTY"));
				sum_bill_amt1 += Long.parseLong(rs.getString("BILL_AMT"));
				sum_stock_qty1 += Long.parseLong(rs.getString("STOCK_QTY"));
				sum_stock_amt1 += Long.parseLong(rs.getString("STOCK_AMT"));
				sum_non_qty1 += Long.parseLong(rs.getString("NON_QTY"));
				sum_non_amt1 += Long.parseLong(rs.getString("NON_AMT"));
				sum_tot_qty1 += Long.parseLong(rs.getString("TOT_QTY"));
				sum_tot_amt1 += Long.parseLong(rs.getString("TOT_AMT"));
				sum_avg_bill_amt1 += Long.parseLong(rs.getString("AVG_BILL_AMT"));
				//sum_rt_due_dt1 += Long.parseLong(rs.getString("RT_DUE_DT"));
				sum_rt_due_amt1 += Long.parseLong(rs.getString("RT_DUE_AMT"));
				count1++;
			}
			
			if (count > 0) {
				subObject = new JSONObject();
				subObject.put("CGP_NM", "");
				subObject.put("IV_TYPE", iv_type);
				subObject.put("ITEM_TYPE", item_type);
				subObject.put("ITEM_CD", "");
				subObject.put("ITEM_NM", "소계");
				subObject.put("BILL_PRC", "");
				subObject.put("BILL_QTY", Long.toString(sum_bill_qty));
				subObject.put("BILL_AMT", Long.toString(sum_bill_amt));
				subObject.put("STOCK_PRC", "");
				subObject.put("STOCK_QTY", Long.toString(sum_stock_qty));
				subObject.put("STOCK_AMT", Long.toString(sum_stock_amt));
				subObject.put("NON_QTY", Long.toString(sum_non_qty));
				subObject.put("NON_AMT", Long.toString(sum_non_amt));
				subObject.put("TOT_QTY", Long.toString(sum_tot_qty));
				subObject.put("TOT_AMT", Long.toString(sum_tot_amt));
				
				subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt));
				
				if (sum_avg_bill_amt > 0) {
					subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
					subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
					//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days) - Math.round((double)sum_rt_due_dt/(double)count)));
				} else {
					subObject.put("ST_DUE_DT", "0");
					subObject.put("RT_DUE_DT", "0");
					//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt/(double)count)));
				}
				subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt));														
				jsonArray.add(subObject);
				
				subObject = new JSONObject();
				subObject.put("CGP_NM", "");
				subObject.put("IV_TYPE", iv_type);
				subObject.put("ITEM_TYPE", "");
				subObject.put("ITEM_CD", "");
				subObject.put("ITEM_NM", "소계");
				subObject.put("BILL_PRC", "");
				subObject.put("BILL_QTY", Long.toString(sum_bill_qty1));
				subObject.put("BILL_AMT", Long.toString(sum_bill_amt1));
				subObject.put("STOCK_PRC", "");
				subObject.put("STOCK_QTY", Long.toString(sum_stock_qty1));
				subObject.put("STOCK_AMT", Long.toString(sum_stock_amt1));
				subObject.put("NON_QTY", Long.toString(sum_non_qty1));
				subObject.put("NON_AMT", Long.toString(sum_non_amt1));
				subObject.put("TOT_QTY", Long.toString(sum_tot_qty1));
				subObject.put("TOT_AMT", Long.toString(sum_tot_amt1));
				
				subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt1));
				
				if (sum_avg_bill_amt1 > 0) {
					subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt1/(double)sum_avg_bill_amt1*(double)days*10)/10.0));
					subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt1/(double)sum_avg_bill_amt1*(double)days*10)/10.0));
					//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt1/(double)sum_avg_bill_amt1*(double)days) - Math.round((double)sum_rt_due_dt1/(double)count1)));
				} else {
					subObject.put("ST_DUE_DT", "0");
					subObject.put("RT_DUE_DT", "0");
					//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt1/(double)count1)));
				}
				subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt1));														
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S1")) {
			
			int year = Integer.parseInt(V_DATE.substring(0, 4)); // 계산할 년도
	        int month = Integer.parseInt(V_DATE.substring(4)); // 계산할 월

	        LocalDate date = LocalDate.of(year, 1, 1); // 해당 년도 1월 1일로 초기화

	        int days = 0;
	        for (int i = 1; i <= month; i++) {
	            days += date.withMonth(i).lengthOfMonth(); // 해당 월의 일수를 더함
	        }
			
			cs = conn.prepareCall("call USP_003_S_ITEM_STK_DAYDIF_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DATE);//V_DATE
			cs.setString(4, "");//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "");//V_CGP_NM
			cs.setString(7, V_IV_TYPE);//V_IV_TYPE
			cs.setString(8, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
			cs.setString(9, "");//V_PARAM1
			cs.setString(10, "");//V_PARAM2
			cs.setString(11, V_USR_ID);//V_USR_ID 		
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(12);
			
			String iv_type = "";
			long sum_bill_qty = 0;
			long sum_bill_amt = 0;
			long sum_stock_qty = 0;
			long sum_stock_amt = 0;
			long sum_non_qty = 0;
			long sum_non_amt = 0;
			long sum_tot_qty = 0;
			long sum_tot_amt = 0;
			long sum_avg_bill_amt = 0;
			//long sum_rt_due_dt = 0;
			long sum_rt_due_amt = 0;
			long count = 0;
			
			long sum_bill_qty1 = 0;
			long sum_bill_amt1 = 0;
			long sum_stock_qty1 = 0;
			long sum_stock_amt1 = 0;
			long sum_non_qty1 = 0;
			long sum_non_amt1 = 0;
			long sum_tot_qty1 = 0;
			long sum_tot_amt1 = 0;
			long sum_avg_bill_amt1 = 0;
			//long sum_rt_due_dt1 = 0;
			long sum_rt_due_amt1 = 0;
			long count1 = 0;

			while (rs.next()) {
				if (iv_type.equals("")) {
					iv_type = rs.getString("IV_TYPE");
				}
				if(!iv_type.equals(rs.getString("IV_TYPE"))) {
					subObject = new JSONObject();
					subObject.put("IV_TYPE", iv_type);
					subObject.put("ITEM_TYPE", "소계");
					subObject.put("BILL_QTY", Long.toString(sum_bill_qty));
					subObject.put("BILL_AMT", Long.toString(sum_bill_amt));
					subObject.put("STOCK_QTY", Long.toString(sum_stock_qty));
					subObject.put("STOCK_AMT", Long.toString(sum_stock_amt));
					subObject.put("NON_QTY", Long.toString(sum_non_qty));
					subObject.put("NON_AMT", Long.toString(sum_non_amt));
					subObject.put("TOT_QTY", Long.toString(sum_tot_qty));
					subObject.put("TOT_AMT", Long.toString(sum_tot_amt));
					
					subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt));
					
					if (sum_avg_bill_amt > 0) {
						subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
						subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
						//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days) - Math.round((double)sum_rt_due_dt/(double)count)));
					} else {
						subObject.put("ST_DUE_DT", "0");
						subObject.put("RT_DUE_DT", "0");
						//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt/(double)count)));
					}
					subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt));														
					jsonArray.add(subObject);
					
					iv_type = rs.getString("IV_TYPE");
					sum_bill_qty = 0;
					sum_bill_amt = 0;
					sum_stock_qty = 0;
					sum_stock_amt = 0;
					sum_non_qty = 0;
					sum_non_amt = 0;
					sum_tot_qty = 0;
					sum_tot_amt = 0;
					sum_avg_bill_amt = 0;
					//sum_rt_due_dt = 0;
					sum_rt_due_amt = 0;
					count = 0;
				}
				subObject = new JSONObject();
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("ITEM_TYPE", rs.getString("ITEM_TYPE"));
				subObject.put("BILL_QTY", rs.getString("BILL_QTY"));
				subObject.put("BILL_AMT", rs.getString("BILL_AMT"));
				subObject.put("STOCK_QTY", rs.getString("STOCK_QTY"));
				subObject.put("STOCK_AMT", rs.getString("STOCK_AMT"));
				subObject.put("NON_QTY", rs.getString("NON_QTY"));
				subObject.put("NON_AMT", rs.getString("NON_AMT"));
				subObject.put("TOT_QTY", rs.getString("TOT_QTY"));
				subObject.put("TOT_AMT", rs.getString("TOT_AMT"));														
				subObject.put("ST_DUE_DT", rs.getString("ST_DUE_DT"));														
				subObject.put("RT_DUE_DT", rs.getString("RT_DUE_DT"));														
				subObject.put("AVG_BILL_AMT", rs.getString("AVG_BILL_AMT"));
				subObject.put("RT_DUE_AMT", rs.getString("RT_DUE_AMT"));
				jsonArray.add(subObject);
				
				sum_bill_qty += Long.parseLong(rs.getString("BILL_QTY"));
				sum_bill_amt += Long.parseLong(rs.getString("BILL_AMT"));
				sum_stock_qty += Long.parseLong(rs.getString("STOCK_QTY"));
				sum_stock_amt += Long.parseLong(rs.getString("STOCK_AMT"));
				sum_non_qty += Long.parseLong(rs.getString("NON_QTY"));
				sum_non_amt += Long.parseLong(rs.getString("NON_AMT"));
				sum_tot_qty += Long.parseLong(rs.getString("TOT_QTY"));
				sum_tot_amt += Long.parseLong(rs.getString("TOT_AMT"));
				sum_avg_bill_amt += Long.parseLong(rs.getString("AVG_BILL_AMT"));
				//sum_rt_due_dt += Long.parseLong(rs.getString("RT_DUE_DT"));
				sum_rt_due_amt += Long.parseLong(rs.getString("RT_DUE_AMT"));
				count++;
				
				sum_bill_qty1 += Long.parseLong(rs.getString("BILL_QTY"));
				sum_bill_amt1 += Long.parseLong(rs.getString("BILL_AMT"));
				sum_stock_qty1 += Long.parseLong(rs.getString("STOCK_QTY"));
				sum_stock_amt1 += Long.parseLong(rs.getString("STOCK_AMT"));
				sum_non_qty1 += Long.parseLong(rs.getString("NON_QTY"));
				sum_non_amt1 += Long.parseLong(rs.getString("NON_AMT"));
				sum_tot_qty1 += Long.parseLong(rs.getString("TOT_QTY"));
				sum_tot_amt1 += Long.parseLong(rs.getString("TOT_AMT"));
				sum_avg_bill_amt1 += Long.parseLong(rs.getString("AVG_BILL_AMT"));
				//sum_rt_due_dt1 += Long.parseLong(rs.getString("RT_DUE_DT"));
				sum_rt_due_amt1 += Long.parseLong(rs.getString("RT_DUE_AMT"));
				count1++;
			}
			
			subObject = new JSONObject();
			subObject.put("IV_TYPE", iv_type);
			subObject.put("ITEM_TYPE", "소계");
			subObject.put("BILL_QTY", Long.toString(sum_bill_qty));
			subObject.put("BILL_AMT", Long.toString(sum_bill_amt));
			subObject.put("STOCK_QTY", Long.toString(sum_stock_qty));
			subObject.put("STOCK_AMT", Long.toString(sum_stock_amt));
			subObject.put("NON_QTY", Long.toString(sum_non_qty));
			subObject.put("NON_AMT", Long.toString(sum_non_amt));
			subObject.put("TOT_QTY", Long.toString(sum_tot_qty));
			subObject.put("TOT_AMT", Long.toString(sum_tot_amt));
			
			subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt));
			
			if (sum_avg_bill_amt > 0) {
				subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
				subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt/(double)sum_avg_bill_amt*(double)days*10)/10.0));
				//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days) - Math.round((double)sum_rt_due_dt/(double)count)));
			} else {
				subObject.put("ST_DUE_DT", "0");
				subObject.put("RT_DUE_DT", "0");
				//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt/(double)count)));
			}
			subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt));														
			jsonArray.add(subObject);
			
			subObject = new JSONObject();
			subObject.put("IV_TYPE", "합계");
			subObject.put("ITEM_TYPE", "소계");
			subObject.put("BILL_QTY", Long.toString(sum_bill_qty1));
			subObject.put("BILL_AMT", Long.toString(sum_bill_amt1));
			subObject.put("STOCK_QTY", Long.toString(sum_stock_qty1));
			subObject.put("STOCK_AMT", Long.toString(sum_stock_amt1));
			subObject.put("NON_QTY", Long.toString(sum_non_qty1));
			subObject.put("NON_AMT", Long.toString(sum_non_amt1));
			subObject.put("TOT_QTY", Long.toString(sum_tot_qty1));
			subObject.put("TOT_AMT", Long.toString(sum_tot_amt1));
			
			subObject.put("RT_DUE_AMT", Long.toString(sum_rt_due_amt1));
			
			if (sum_avg_bill_amt1 > 0) {
				subObject.put("ST_DUE_DT", Double.toString(Math.round((double)sum_tot_amt1/(double)sum_avg_bill_amt1*(double)days*10)/10.0));
				subObject.put("RT_DUE_DT", Double.toString(Math.round((double)sum_rt_due_amt1/(double)sum_avg_bill_amt1*(double)days*10)/10.0));
				//subObject.put("TG_DUE_RATE", Long.toString(Math.round((double)sum_tot_amt/(double)sum_avg_bill_amt*(double)days) - Math.round((double)sum_rt_due_dt/(double)count)));
			} else {
				subObject.put("ST_DUE_DT", "0");
				subObject.put("RT_DUE_DT", "0");
				//subObject.put("TG_DUE_RATE", Long.toString(0 - Math.round((double)sum_rt_due_dt/(double)count)));
			}
			subObject.put("AVG_BILL_AMT", Long.toString(sum_avg_bill_amt1));														
			jsonArray.add(subObject);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("S2")) {
			
			cs = conn.prepareCall("call USP_003_S_ITEM_STK_DAYDIF_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_DATE);//V_DATE
			cs.setString(4, "");//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "");//V_CGP_NM
			cs.setString(7, "");//V_IV_TYPE
			cs.setString(8, "");//V_GROUP_TYPE_CD
			cs.setString(9, "");//V_PARAM1
			cs.setString(10, "");//V_PARAM2
			cs.setString(11, V_USR_ID);//V_USR_ID 		
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(12);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("MON", rs.getString("MON"));
				subObject.put("BILL_AMT", rs.getString("BILL_AMT"));
				subObject.put("STOCK_AMT", rs.getString("STOCK_AMT"));
				subObject.put("NON_AMT", rs.getString("NON_AMT"));
				subObject.put("TOT_AMT", rs.getString("TOT_AMT"));														
				subObject.put("ST_DUE_DT", rs.getString("ST_DUE_DT"));														
				subObject.put("WORK_DT", rs.getString("WORK_DT"));														
				subObject.put("ST_STOCK_AMT", rs.getString("ST_STOCK_AMT"));														
				subObject.put("RT_DUE_DT", rs.getString("RT_DUE_DT"));														
				subObject.put("RT_DUE_AMT", rs.getString("RT_DUE_AMT"));
				subObject.put("AVG_BILL_AMT", rs.getString("AVG_BILL_AMT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CHART")) {
			
			cs = conn.prepareCall("call USP_003_S_ITEM_STK_DAYDIF_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_DATE
			cs.setString(4, "");//V_ITEM_CD 
			cs.setString(5, "");//V_ITEM_NM 
			cs.setString(6, "");//V_CGP_NM
			cs.setString(7, "");//V_IV_TYPE
			cs.setString(8, "");//V_GROUP_TYPE_CD
			cs.setString(9, V_FROM_DT);//V_FROM_DT
			cs.setString(10, V_TO_DT);//V_TO_DT
			cs.setString(11, V_USR_ID);//V_USR_ID 		
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			rs = (ResultSet) cs.getObject(12);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("REG_DT", rs.getString("REG_DT"));
				subObject.put("BILL_AMT", rs.getString("BILL_AMT"));
				subObject.put("STK_AMT", rs.getString("STK_AMT"));
				subObject.put("ST_DT", rs.getString("ST_DT"));
				subObject.put("ST_DUE_DT", rs.getString("ST_DUE_DT"));														
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("EX")) {
			
			String strSql = " SET NOCOUNT ON; exec USP_A_INVENTORY_TONGHAP_NEW 'I','" + V_DATE + "'";
			e_cs = e_conn.prepareCall("{call dbo.getData(?)}");
			e_cs.setString(1, strSql); 
			
			e_cs.executeQuery();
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
		if (e_cs != null) try {
			e_cs.close();
		} catch (SQLException ex) {}
		if (e_rs != null) try {
			e_rs.close();
		} catch (SQLException ex) {}
		if (e_stmt != null) try {
			e_stmt.close();
		} catch (SQLException ex) {}
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>


