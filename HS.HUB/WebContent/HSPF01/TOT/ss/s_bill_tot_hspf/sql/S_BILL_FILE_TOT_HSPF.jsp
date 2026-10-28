<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@page import="java.io.File"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>
<%@page import="java.util.Iterator"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>

<!-- XSSF (xlsx) 관련 import -->
<%@page import="org.apache.poi.xssf.usermodel.XSSFWorkbook"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFSheet"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFRow"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFCell"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFCellStyle"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFFont"%>

<%@page import="org.apache.poi.ss.usermodel.IndexedColors"%>
<%@page import="org.apache.poi.ss.usermodel.CellStyle"%>
<%@page import="org.apache.poi.ss.usermodel.Font"%>
<%@page import="org.apache.poi.ss.usermodel.BorderStyle"%>
<%@page import="org.apache.poi.ss.usermodel.FillPatternType"%>
<%@page import="org.apache.poi.ss.usermodel.HorizontalAlignment"%>
<%@page import="org.apache.poi.ss.usermodel.VerticalAlignment"%>
<%@page import="org.apache.poi.ss.util.CellRangeAddress"%>

<!-- 사용 안 하게 된 HSSF 계열 import는 제거하거나 주석 처리 -->
<!-- %@page import="org.apache.poi.hssf.usermodel.*"% -->

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.Files"%>
<%@ page import="java.nio.file.LinkOption"%>
<%@ page import="java.util.Map.Entry"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>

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
		String V_BILL_NO = request.getParameter("V_BILL_NO") == null ? "" : request.getParameter("V_BILL_NO").toUpperCase();
		String V_TITLE = request.getParameter("V_TITLE") == null ? "" : request.getParameter("V_TITLE");
		String V_FILE_NAME = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");

		if (V_TYPE.equals("EX")) {

			// ▼ XSSFWorkbook으로 변경
			XSSFWorkbook wb = new XSSFWorkbook();
			XSSFSheet sheet = wb.createSheet("sheet");
			XSSFRow row = null;
			XSSFCell cell = null;

			// ▼ 각 셀 스타일도 XSSFCellStyle로 선언
			XSSFCellStyle style = wb.createCellStyle();
			style.setAlignment(HorizontalAlignment.CENTER);           // 가로 중앙
			style.setVerticalAlignment(VerticalAlignment.CENTER);     // 세로 중앙
			XSSFFont font = wb.createFont();
			font.setBold(true);                          // setBoldweight(Font.BOLDWEIGHT_BOLD) 대신
			font.setFontHeight((short) 400);             // (short)400 -> 약 20pt 정도
			font.setFontName("맑은 고딕");
			style.setFont(font);

			XSSFCellStyle style1 = wb.createCellStyle();
			style1.setAlignment(HorizontalAlignment.CENTER);
			style1.setVerticalAlignment(VerticalAlignment.CENTER);
			XSSFFont font1 = wb.createFont();
			font1.setBold(true);
			font1.setFontHeight((short) 250);           // (short)250 -> 약 12.5pt
			font1.setFontName("맑은 고딕");
			style1.setFont(font1);
			style1.setBorderBottom(BorderStyle.THIN);
			style1.setBorderRight(BorderStyle.THIN);
			style1.setBorderLeft(BorderStyle.MEDIUM);
			style1.setBorderTop(BorderStyle.MEDIUM);
			style1.setFillForegroundColor(IndexedColors.GREY_25_PERCENT.getIndex());
			style1.setFillPattern(FillPatternType.SOLID_FOREGROUND);

			XSSFCellStyle style2 = wb.createCellStyle();
			style2.setAlignment(HorizontalAlignment.CENTER);
			style2.setVerticalAlignment(VerticalAlignment.CENTER);
			XSSFFont font2 = wb.createFont();
			font2.setFontHeight((short) 230);        // 약 11.5pt
			font2.setFontName("맑은 고딕");
			style2.setFont(font2);
			style2.setBorderBottom(BorderStyle.THIN);
			style2.setBorderRight(BorderStyle.THIN);
			style2.setBorderLeft(BorderStyle.MEDIUM);
			style2.setBorderTop(BorderStyle.MEDIUM);

			XSSFCellStyle style3 = wb.createCellStyle();
			style3.setAlignment(HorizontalAlignment.CENTER);
			style3.setVerticalAlignment(VerticalAlignment.CENTER);
			XSSFFont font3 = wb.createFont();
			font3.setFontHeight((short) 230);
			font3.setFontName("맑은 고딕");
			style3.setFont(font3);
			style3.setBorderBottom(BorderStyle.THIN);
			style3.setBorderRight(BorderStyle.THIN);
			style3.setBorderLeft(BorderStyle.MEDIUM);
			style3.setBorderTop(BorderStyle.MEDIUM);
			style3.setFillForegroundColor(IndexedColors.CORAL.getIndex());
			style3.setFillPattern(FillPatternType.SOLID_FOREGROUND);

			// 열 너비
			sheet.setColumnWidth(0, 5000);
			sheet.setColumnWidth(1, 9000);
			sheet.setColumnWidth(2, 5000);
			sheet.setColumnWidth(3, 7000);
			sheet.setColumnWidth(4, 7000);
			sheet.setColumnWidth(5, 5000);
			sheet.setColumnWidth(6, 5000);

			// 첫 번째 행 (제목)
			row = sheet.createRow((short) 0);
			row.setHeightInPoints(60);
			cell = row.createCell((short) 0);
			cell.setCellValue(V_TITLE);
			cell.setCellStyle(style);

			// 두 번째 행 (헤더)
			row = sheet.createRow((short) 1);
			row.setHeightInPoints(30);
			cell = row.createCell((short) 0);
			cell.setCellValue("품목코드");
			cell.setCellStyle(style1);

			cell = row.createCell((short) 1);
			cell.setCellValue("품목명");
			cell.setCellStyle(style1);

			cell = row.createCell((short) 2);
			cell.setCellValue("출고일");
			cell.setCellStyle(style1);

			cell = row.createCell((short) 3);
			cell.setCellValue("매출확정계근중량");
			cell.setCellStyle(style1);

			cell = row.createCell((short) 4);
			cell.setCellValue("매출단가");
			cell.setCellStyle(style1);

			cell = row.createCell((short) 5);
			cell.setCellValue("자국금액");
			cell.setCellStyle(style1);

			cell = row.createCell((short) 6);
			cell.setCellValue("부가세금액");
			cell.setCellStyle(style1);

			int j = 2;
			double tot_bill_qty = 0;
			double tot_bill_loc_amt = 0;
			double tot_vat_amt = 0;

			cs = conn.prepareCall("call USP_003_S_BILL_D_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "SD");//V_TYPE
			cs.setString(3, V_BILL_NO);//V_BILL_NO
			cs.setString(4, "");//V_BILL_SEQ
			cs.setString(5, "");//V_ITEM_CD
			cs.setString(6, "");//V_BILL_QTY
			cs.setString(7, "");//V_BILL_PRC
			cs.setString(8, "");//V_BILL_AMT
			cs.setString(9, "");//V_BILL_LOC_AMT
			cs.setString(10, "");//V_COST_CD
			cs.setString(11, "");//V_VAT_TYPE
			cs.setString(12, "");//V_VAT_AMT
			cs.setString(13, "");//V_DN_NO
			cs.setString(14, "");//V_DN_SEQ
			cs.setString(15, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);

			cs.executeQuery();
			rs = (ResultSet) cs.getObject(16);

			while (rs.next()) {
				row = sheet.createRow((short) j);
				row.setHeightInPoints(40);

				cell = row.createCell((short) 0);
				cell.setCellValue(rs.getString("ITEM_CD"));
				cell.setCellStyle(style2);

				cell = row.createCell((short) 1);
				cell.setCellValue(rs.getString("ITEM_NM"));
				cell.setCellStyle(style2);

				cell = row.createCell((short) 2);
				cell.setCellValue(rs.getString("DN_DT"));
				cell.setCellStyle(style2);

				cell = row.createCell((short) 3);
				cell.setCellValue(String.format("%,.4f", Double.parseDouble(rs.getString("BILL_QTY"))));
				tot_bill_qty += Double.parseDouble(rs.getString("BILL_QTY"));
				cell.setCellStyle(style2);

				cell = row.createCell((short) 4);
				cell.setCellValue(String.format("%,.4f", Double.parseDouble(rs.getString("BILL_PRC"))));
				cell.setCellStyle(style2);

				cell = row.createCell((short) 5);
				cell.setCellValue(String.format("%,.0f", Double.parseDouble(rs.getString("BILL_LOC_AMT"))));
				tot_bill_loc_amt += Double.parseDouble(rs.getString("BILL_LOC_AMT"));
				cell.setCellStyle(style2);

				cell = row.createCell((short) 6);
				cell.setCellValue(String.format("%,.0f", Double.parseDouble(rs.getString("VAT_AMT"))));
				tot_vat_amt += Double.parseDouble(rs.getString("VAT_AMT"));
				cell.setCellStyle(style2);

				j++;
			}

			// 합계
			row = sheet.createRow((short) j);
			row.setHeightInPoints(40);

			cell = row.createCell((short) 0);
			cell.setCellValue("합계");
			cell.setCellStyle(style3);

			cell = row.createCell((short) 1);
			cell.setCellValue("");
			cell.setCellStyle(style3);

			cell = row.createCell((short) 2);
			cell.setCellValue("");
			cell.setCellStyle(style3);

			cell = row.createCell((short) 3);
			cell.setCellValue(String.format("%,.4f", tot_bill_qty));
			cell.setCellStyle(style3);

			cell = row.createCell((short) 4);
			cell.setCellValue("");
			cell.setCellStyle(style3);

			cell = row.createCell((short) 5);
			cell.setCellValue(String.format("%,.0f", tot_bill_loc_amt));
			cell.setCellStyle(style3);

			cell = row.createCell((short) 6);
			cell.setCellValue(String.format("%,.0f", tot_vat_amt));
			cell.setCellStyle(style3);

			// 병합
			sheet.addMergedRegion(new CellRangeAddress(0, 0, 0, 6));

			long curr = System.currentTimeMillis();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));

			// ▼ 저장 파일명을 .xlsx로 변경
			String file_name = "마감내역서_" + time + ".xlsx";

			// (서버 환경 예시) 
			FileOutputStream outFile = new FileOutputStream("/data/S_BILL/" + file_name);
			wb.write(outFile);
			outFile.close();

			System.out.println("엑셀파일(.xlsx) 생성 성공");

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(file_name);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("D")) {

			// ▼ 다운로드 로직은 동일, 생성된 파일명이 .xlsx라는 점만 달라짐
			String savePath = "/data/S_BILL/";
			String filename = V_FILE_NAME;
			String orgfilename = V_FILE_NAME;

			InputStream in = null;
			OutputStream os = null;
			File file = null;
			boolean skip = false;
			String client = "";

			try {
				file = new File(savePath, filename);
				in = new FileInputStream(file);
			} catch (FileNotFoundException fe) {
				skip = true;
			}

			client = request.getHeader("User-Agent");

			response.reset();
			response.setContentType("application/octet-stream");
			response.setHeader("Content-Description", "JSP Generated Data");

			if (!skip) {
				if (client.indexOf("MSIE") != -1) {
					response.setHeader("Content-Disposition",
						"attachment; filename=" + new String(orgfilename.getBytes("KSC5601"), "ISO8859_1"));
				} else {
					orgfilename = new String(orgfilename.getBytes("utf-8"), "iso-8859-1");
					response.setHeader("Content-Disposition",
						"attachment; filename=\"" + orgfilename + "\"");
					response.setHeader("Content-Type", "application/octet-stream; charset=utf-8");
				}

				response.setHeader("Content-Length", "" + file.length());

				out.clear();
				out = pageContext.pushBody();

				os = response.getOutputStream();
				byte b[] = new byte[(int) file.length()];
				int leng = 0;

				while ((leng = in.read(b)) > 0) {
					os.write(b, 0, leng);
				}
			}
			in.close();
			os.close();
		}
	} catch (Exception e) {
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
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>
