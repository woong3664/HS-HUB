<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<html>
<head>
<style>
.bg-gray {
	background-color: #e0e0e0;
}

.bg-green {
	background-color: #D8F6CE;
}

.bg-red .x-change-cell {
	background-color: #ffd8d8;
}

.blue-btn .x-btn-inner {
	color: #3367d6 !important;
	font-weight: 600;
	font-size: 13px;
}
</style>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta http-equiv="X-UA-Compatible" content="IE=Edge,chrome=1">
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/ext-all.js'/>"></script>
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/classic/theme-triton/theme-triton.js'/>"></script>
<link
	href="<c:url value='/'/>ext6.5/build/classic/theme-triton/resources/theme-triton-all.css"
	rel="stylesheet" type="text/css">
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/packages/ux/classic/ux.js'/>"></script>
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/packages/exporter/build/classic/exporter.js'/>"></script>
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/classic/locale/locale-ko.js'/>"></script>
<script type="text/javascript" src="app.js"></script>
<link
	href="<c:url value='/'/>ext6.5/build/packages/font-awesome/resources/font-awesome-all.css"
	rel="stylesheet" type="text/css">
<link href="<c:url value='/'/>HSPF01/common/css/HSPF01_style.css"
	rel="stylesheet" type="text/css">
<script type="text/javascript"
	src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.15.3/xlsx.full.min.js">
	
</script>
<%-- @include file = "/HSPF01/common/popup/Popup.jsp"--%>
</head>
<body>
</body>
</html>

<%
	String user_id = (String) session.getAttribute("user_id");
	String comp_id = (String) session.getAttribute("comp_id");

	if (user_id == null || user_id.equals("") || comp_id == null || comp_id.equals("")) {
		out.println(
				"<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	}
%>



<script>
	var selectedFile;

	function EventChange(e) {
		//var store = Ext.create('S_B_BP_BILL_CLOSE_HSPF.store.MyStore2');
		var grid = Ext.getCmp('grid1');
		var store = grid.getStore();
		var flag = '';
		var msg = '';
		var files = itemFile.files;
		selectedFile = e.target.files[0];

		if (selectedFile) {
			var fileReader = new FileReader();
			fileReader.onload = function(event) {
				var data = event.target.result;

				var workbook = XLSX.read(data, {
					type : "binary",
				});

				workbook.SheetNames.forEach(function(sheet) {
					let rowObject = XLSX.utils.sheet_to_row_object_array(workbook.Sheets[sheet], {
						raw : false,
						cellDates : true
					});
					let comp_nm = '';
					let bf_comp_nm = '';
					let bill_no = '';
					for (let i = 1; i < rowObject.length; i++) {
						let row = rowObject[i];
						//console.log('row = ', row);
						var reg = row.매출마감단가등록;
						var regYN = '';
						if (reg === '미등록') {
							regYN = 'N';
						} else {
							regYN = 'Y';
						}
						let tempStore = Ext.create('Ext.data.Store', {
							proxy : {
								type : 'ajax',
								url : 'sql/S_B_BP_BILL_CLOSE_HSPF.jsp',
								reader : {
									type : 'json',
									rootProperty : 'resultList'
								}
							}
						});
						if (regYN === 'N') {

							tempStore.load({
								params : {
									V_TYPE : 'EX_S',
									V_COMP_ID : parent.Ext.getCmp('GCOMP_ID').getValue(),
									V_USR_ID : parent.Ext.getCmp('GUSER_ID').getValue(),
									V_DN_NO : row.__EMPTY_18,
									V_DN_SEQ : row.__EMPTY_19,
								},
								callback : function(records, operation, success) {
									var dataStore = records[0].data;
									var diff_qty = dataStore.DIFF_QTY;

									var pay_dur = dataStore.PAY_DUR;
									if (Number(diff_qty) > 0) {
										if (flag !== 'F') {
											flag = 'T';
										}
									} else {
										flag = 'F';
									}

									if (i === rowObject.length - 1) {
										if (flag === 'T') {
											for (let j = 1; j < rowObject.length; j++) {
												let row = rowObject[j];
												reg = row.매출마감단가등록;
												regYN = '';
												if (reg === '미등록') {
													regYN = 'N';
												} else {
													regYN = 'Y';
												}
												if (regYN === 'N') {
													comp_nm = row.__EMPTY_3;

													var vat_yn = 'N';
													if (row.__EMPTY_16 === 'A') {
														vat_yn = 'Y';
													}

													var dn_qty = row.__EMPTY_6.replace(/,/g, '');
													var dn_prc = row.__EMPTY_7.replace(/,/g, '');

													var xch_rate = '1';

													var bill_amt = (dn_qty * dn_prc).toFixed(4);
													var bill_loc_amt = Math.round((dn_qty * dn_prc).toFixed(4) * xch_rate);
													var vat_rate = row.__EMPTY_17;
													var vat_amt = Math.floor(Math.round((dn_qty * dn_prc).toFixed(4) * xch_rate) * vat_rate / 100);

													var billDt = Ext.getCmp('V_BILL_DT').getValue();
													var dnIssueDt = new Date();

													dnIssueDt = Ext.Date.add(billDt, Ext.Date.DAY, Number(pay_dur));
													if (dnIssueDt.getDate() <= 15) {
														dnIssueDt.setDate(15);
													} else {
														dnIssueDt = Ext.Date.getLastDateOfMonth(dnIssueDt);
													}
													var rec = Ext.create('S_B_BP_BILL_CLOSE_HSPF.model.MyModel', {
														REG : row.매출마감단가등록,
														TO_SALES_GRP_NM : row.__EMPTY,
														WRT_USR_NM : row.__EMPTY_1,
														DN_DT : row.__EMPTY_2,
														BP_NM : row.__EMPTY_3,
														M_BP_NM : row.__EMPTY_4,
														ITEM_NM : row.__EMPTY_5,
														DN_QTY : dn_qty,
														DN_PRC : dn_prc,
														REMARK : row.__EMPTY_8,
														BL_DOC_NO : row.__EMPTY_9,
														DN_AMT : bill_amt,
														ITEM_CD : row.__EMPTY_11,
														IV_PRC : row.__EMPTY_12,
														SALE_TYPE_NM : row.__EMPTY_13,
														IN_TERMS_NM : row.__EMPTY_14,
														PAY_METH_NM : row.__EMPTY_15,
														VAT_TYPE : row.__EMPTY_16,
														VAT_RATE : row.__EMPTY_17,
														DN_NO : row.__EMPTY_18,
														DN_SEQ : row.__EMPTY_19,
														BILL_NO : row.__EMPTY_20,

														V_COMP_ID : parent.Ext.getCmp('GCOMP_ID').getValue(),
														V_TYPE : 'I',
														V_BILL_DT : Ext.getCmp('V_BILL_DT').getValue(),
														V_SALE_TYPE_NM : row.__EMPTY_13,
														V_BP_NM : row.__EMPTY_3,
														V_ITEM_CD : row.__EMPTY_11,
														V_DN_QTY : dn_qty,
														V_DN_PRC : dn_prc,
														V_DN_AMT : bill_amt,
														V_PAY_METH_NM : row.__EMPTY_15,
														V_TO_SALES_GRP_NM : row.__EMPTY,
														V_VAT_TYPE : row.__EMPTY_16,
														V_REMARK : row.__EMPTY_8,
														V_DN_NO : row.__EMPTY_18,
														V_DN_SEQ : row.__EMPTY_19,
														V_IN_TERMS_NM : row.__EMPTY_14,
														V_CUR : 'KRW',
														V_XCHG_RT : 1,
														V_VAT_INC : vat_yn,
														V_DN_ISSUE_DT : dnIssueDt,
														V_TAX_CD : 'TX1',
														V_CFM_YN : 'N',
														V_COST_CD : 'A109',
														V_VAT_AMT : vat_amt,
														V_BILL_LOC_AMT : bill_loc_amt,
														V_BILL_NO : bill_no,
														V_BF_BP_NM : bf_comp_nm,
														V_USR_ID : parent.Ext.getCmp('GUSER_ID').getValue()
													});

													store.add(rec);
												}
											}
										} else {
											Ext.Msg.alert('확인', "이미 처리된 자료가 있습니다.");
										}
										/* 									
										 if (store.getCount() > 0) {
										 store.sync({
										 callback : function(records, operation, success) {
										 var tbController = S_B_BP_BILL_CLOSE_HSPF.app.getController("TbButtonController");
										 tbController.selBtnClick();
										 Ext.toast({
										 title : ' ',
										 timeout : 1000,
										 html : '저장완료',
										 style : 'text-align: center',
										 align : 't',
										 width : 130,
										 });
										 }
										 });
										 } 
										 */
									}
								},
							});
						}
					}
				});
			};
			fileReader.readAsBinaryString(selectedFile);

			var inputFile = document.getElementById('inputFile');
			inputFile.value = "";
		}
	}
</script>
