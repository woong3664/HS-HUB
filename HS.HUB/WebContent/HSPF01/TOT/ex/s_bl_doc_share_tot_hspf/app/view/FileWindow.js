Ext.define('S_BL_DOC_SHARE_TOT_HSPF.view.FileWindow', {
	extend: 'Ext.window.Window',
	alias: 'widget.filewindow',

	requires: [
		'S_BL_DOC_SHARE_TOT_HSPF.view.FileWindowViewModel',
		'Ext.container.Container',
		'Ext.form.Label',
		'Ext.form.field.File',
		'Ext.button.Button'
	],

	viewModel: {
		type: 'filewindow'
	},
	height: 500,
	width: 700,
	title: '■ Upload File',
	modal: true,
	floating: true,
	initComponent: function () {
		var me = this;
		me.callParent(arguments);
		me.mon(Ext.getBody(), 'click', function (el, e) {
			me.close(me.closeAction);
		}, me, { delegate: '.x-mask' });
	},
	layout: {
		type: 'vbox',
		align: 'stretch'
	},
	items: [
		{
			xtype: 'form',
			width: 400,
			bodyPadding: 10,
			layout: {
				type: 'hbox',
				align: 'stretch'
			},
			items: [{
				xtype: 'textfield',
				id: 'W_INV_NO',
				fieldLabel: 'W_INV_NO',
				maxWidth: 0,
				minWidth: 0,
				width: 0,
				hidden: true,
			}, {
				xtype: 'textfield',
				id: 'W_DOC_TYPE',
				fieldLabel: 'W_DOC_TYPE',
				maxWidth: 0,
				minWidth: 0,
				width: 0,
				hidden: true,
			}, {
				xtype: 'textfield',
				id: 'W_INVOICE_NO',
				fieldLabel: 'W_INVOICE_NO',
				maxWidth: 0,
				minWidth: 0,
				width: 0,
				hidden: true,
			}, {
				xtype: 'textfield',
				id: 'W_CNT_NM',
				fieldLabel: 'W_CNT_NM',
				maxWidth: 0,
				minWidth: 0,
				width: 0,
				hidden: true,
			}, {
				xtype: 'textfield',
				id: 'W_DOC_TYPE2',
				fieldLabel: 'W_DOC_TYPE2',
				maxWidth: 0,
				minWidth: 0,
				width: 0,
				hidden: true,
			}, {
				xtype: 'textfield',
				id: 'W_FORW_BP_CD',
				fieldLabel: 'W_FORW_BP_CD',
				maxWidth: 0,
				minWidth: 0,
				width: 0,
				value: '',
				hidden: true,
			}, {
				xtype: 'filefield',
				name: 'file',
				id: 'fileName1',
				fieldLabel: '파일',
				minWidth: 685,
				labelWidth: 120,
				msgTarget: 'side',
				allowBlank: false,
				anchor: '60%',
				buttonText: '파일첨부',
				emptyText: '첨부파일을 여기에 끌어다 놓거나 파일첨부 버튼을 클릭해주세요.',
				listeners: {
					afterrender: function (view) {
						//debugger;
						//input type="file" 태그 속성중  multiple이라는 속성 추가
						view.fileInputEl.set({
							multiple: 'multiple'
						});
						var body = view.el;
						var form = this.up('form').getForm();

						if (window.File && window.FileList && window.FileReader) {
							this.target = new Ext.drag.Target({
								element: body,
								listeners: {
									scope: this,
									drop: {
										fn: 'drop',
										element: body
									},
									dragenter: {
										fn: 'dragenter',
										element: body
									},
									dragleave: {
										fn: 'dragleave',
										element: body
									},
								}
							});
						} else {
							Ext.getCmp('fileName1').addCls('nosupport');
						}
					},

					change: function (object, value, eOpts) {

						var form = this.up('form').getForm();
						if (form.isValid()) {
							var V_INV_NO = Ext.getCmp('W_INV_NO').getValue();
							var V_DOC_TYPE = Ext.getCmp('W_DOC_TYPE').getValue();
							if ((Ext.getCmp('W_DOC_TYPE2').getValue() == 'C' || Ext.getCmp('W_FORW_BP_CD').getValue() == 'N') && Ext.getCmp('GBP_CD').getValue() == '00000' && Ext.getCmp('W_DOC_TYPE').getValue() == 'T') {
								V_DOC_TYPE = 'BL';
							}
							var V_INVOICE_NO = Ext.getCmp('W_INVOICE_NO').getValue();
							var V_COMP_ID = Ext.getCmp('GCOMP_ID').getValue();
							var V_USR_ID = Ext.getCmp('GUSER_ID').getValue();
							var params = 'V_TYPE=I&V_INV_NO=' + V_INV_NO + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_INVOICE_NO=' + V_INVOICE_NO + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

							form.submit({
								url: 'sql/S_BL_DOC_SHARE_FILE_HSPF.jsp?' + params,
								waitMsg: 'Uploading your file...',

								success: function (fp, res) {
									var fileStore = Ext.getStore('FileStore');
									fileStore.removeAll();
									fileStore.load({
										params: {
											V_TYPE: 'S',
											V_COMP_ID: V_COMP_ID,
											V_INV_NO: V_INV_NO,
											V_INVOICE_NO: V_INVOICE_NO,
											V_DOC_TYPE: Ext.getCmp('W_DOC_TYPE').getValue(),
											V_USR_ID: V_USR_ID,
										},
										callback: function (records, operations, success) {
											Ext.toast({
												title: ' ',
												timeout: 1000,
												html: '파일첨부완료',
												style: 'text-align: center',
												align: 't',
												width: 130,
											});
										}
									});
									object.fileInputEl.set({
										multiple: 'multiple'
									});

								},
								failure: function (fp, o) {
									var fileStore = Ext.getStore('FileStore');
									fileStore.removeAll();
									fileStore.load({
										params: {
											V_TYPE: 'S',
											V_COMP_ID: V_COMP_ID,
											V_INV_NO: V_INV_NO,
											V_INVOICE_NO: V_INVOICE_NO,
											V_DOC_TYPE: Ext.getCmp('W_DOC_TYPE').getValue(),
											V_USR_ID: V_USR_ID,
										},
										callback: function (records, operations, success) {
											Ext.toast({

												title: ' ',
												timeout: 1000,
												html: '파일첨부완료',
												style: 'text-align: center',
												align: 'd',
												width: 130,
											});
										}
									});
									object.fileInputEl.set({
										multiple: 'multiple'
									});

								}

							});
						}
					}
				},
				drop: function (target, info) {
					var store = Ext.create('Ext.data.Store', {
						fields: ['name', 'size', 'file', 'status']
					});

					Ext.Array.forEach(Ext.Array.from(info.files), function (file) {
						store.add({
							file: file,
							name: file.name,
							size: file.size,
							status: 'Ready'

						});
					});

					for (var i = 0; i < store.data.items.length; i++) {
						if (!(store.getData().getAt(i).data.status === "Uploaded")) {
							store.getData().getAt(i).data.status = "Uploading";
							store.getData().getAt(i).commit();

							var V_INV_NO = Ext.getCmp('W_INV_NO').getValue();
							var V_DOC_TYPE = Ext.getCmp('W_DOC_TYPE').getValue();
							if ((Ext.getCmp('W_DOC_TYPE2').getValue() == 'C' || Ext.getCmp('W_FORW_BP_CD').getValue() == 'N') && Ext.getCmp('GBP_CD').getValue() == '00000' && Ext.getCmp('W_DOC_TYPE').getValue() == 'T') {
								V_DOC_TYPE = 'BL';
							}
							var V_INVOICE_NO = Ext.getCmp('W_INVOICE_NO').getValue();
							var V_COMP_ID = Ext.getCmp('GCOMP_ID').getValue();
							var V_USR_ID = Ext.getCmp('GUSER_ID').getValue();

							var params = 'V_TYPE=I&V_INV_NO=' + V_INV_NO + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_INVOICE_NO=' + V_INVOICE_NO + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

							var xhr = new XMLHttpRequest();
							var fd = new FormData();
							fd.append("serverTimeDiff", 0);
							xhr.open("POST", 'sql/S_BL_DOC_SHARE_FILE_HSPF.jsp?' + params, false);
							fd.append('index', i);
							fd.append('file', store.getData().getAt(i).data.file);
							xhr.setRequestHeader("serverTimeDiff", 0);

							xhr.send(fd);
						}
					}

					var fileStore = Ext.getStore('FileStore');
					fileStore.removeAll();
					fileStore.load({
						params: {
							V_TYPE: 'S',
							V_COMP_ID: V_COMP_ID,
							V_INV_NO: Ext.getCmp('W_INV_NO').getValue(),
							V_DOC_TYPE: Ext.getCmp('W_DOC_TYPE').getValue(),
							V_INVOICE_NO: Ext.getCmp('W_INVOICE_NO').getValue(),
							V_USR_ID: V_USR_ID,
						},
						callback: function (records, operations, success) {
							Ext.toast({
								title: ' ',
								timeout: 1000,
								html: '파일첨부완료',
								style: 'text-align: center',
								align: 't',
								width: 130,
							});

							Ext.getCmp('fileName1').removeCls('my-text');
						}
					});
				},

				dragenter: function () {
					Ext.getCmp('fileName1').addCls('my-text');
				},

				dragleave: function () {
					Ext.getCmp('fileName1').removeCls('my-text');
				},
			}, {
				xtype: 'button',
				id: 'fileCoaBtn',
				margin: '0 0 0 5',
				text: '성적서끌고오기',
				style: 'background-color: white; border: 0.5px solid #3367d6;',
				cls: 'blue-button',
			},],
		},
		{
			xtype: 'form',
			width: 400,
			bodyPadding: 10,
			items: [{
				xtype: 'filefield',
				name: 'file',
				id: 'fileName2',
				fieldLabel: '원산지증명서첨부',
				labelWidth: 120,
				msgTarget: 'side',
				allowBlank: false,
				emptyText: '첨부파일을 여기에 끌어다 놓거나 파일첨부 버튼을 클릭해주세요.',
				hidden: true,
				anchor: '60%',
				buttonText: '파일첨부',
				listeners: {
					afterrender: function (view) {
						//debugger;
						//input type="file" 태그 속성중  multiple이라는 속성 추가
						view.fileInputEl.set({
							multiple: 'multiple'
						});
						var body = view.el;
						var form = this.up('form').getForm();

						if (window.File && window.FileList && window.FileReader) {
							this.target = new Ext.drag.Target({
								element: body,
								listeners: {
									scope: this,
									drop: {
										fn: 'drop',
										element: body
									},
									dragenter: {
										fn: 'dragenter',
										element: body
									},
									dragleave: {
										fn: 'dragleave',
										element: body
									},
								}
							});
						} else {
							Ext.getCmp('fileName2').addCls('nosupport');
						}
					},
					change: function (object, value, eOpts) {

						var form = this.up('form').getForm();
						if (form.isValid()) {
							var V_INV_NO = Ext.getCmp('W_INV_NO').getValue();
							var V_DOC_TYPE = '';
							if (Ext.getCmp('W_DOC_TYPE').getValue() == 'T') {
								V_DOC_TYPE = 'INV_ETC'
							} else {
								V_DOC_TYPE = 'COO';
							}
							var V_INVOICE_NO = Ext.getCmp('W_INVOICE_NO').getValue();
							var V_COMP_ID = Ext.getCmp('GCOMP_ID').getValue();
							var V_USR_ID = Ext.getCmp('GUSER_ID').getValue();
							var params = 'V_TYPE=I&V_INV_NO=' + V_INV_NO + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_INVOICE_NO=' + V_INVOICE_NO + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

							form.submit({
								url: 'sql/S_BL_DOC_SHARE_FILE_HSPF.jsp?' + params,
								waitMsg: 'Uploading your file...',

								success: function (fp, res) {
									var fileStore = Ext.getStore('FileStore');
									fileStore.removeAll();
									fileStore.load({
										params: {
											V_TYPE: 'S',
											V_COMP_ID: V_COMP_ID,
											V_INV_NO: V_INV_NO,
											V_INVOICE_NO: V_INVOICE_NO,
											V_DOC_TYPE: Ext.getCmp('W_DOC_TYPE').getValue(),
											V_USR_ID: V_USR_ID,
										},
										callback: function (records, operations, success) {
											Ext.toast({
												title: ' ',
												timeout: 1000,
												html: '파일첨부완료',
												style: 'text-align: center',
												align: 't',
												width: 130,
											});
										}
									});
									object.fileInputEl.set({
										multiple: 'multiple'
									});

								},
								failure: function (fp, o) {
									var fileStore = Ext.getStore('FileStore');
									fileStore.removeAll();
									fileStore.load({
										params: {
											V_TYPE: 'S',
											V_COMP_ID: V_COMP_ID,
											V_INV_NO: V_INV_NO,
											V_INVOICE_NO: V_INVOICE_NO,
											V_DOC_TYPE: Ext.getCmp('W_DOC_TYPE').getValue(),
											V_USR_ID: V_USR_ID,
										},
										callback: function (records, operations, success) {
											Ext.toast({

												title: ' ',
												timeout: 1000,
												html: '파일첨부완료',
												style: 'text-align: center',
												align: 'd',
												width: 130,
											});
										}
									});
									object.fileInputEl.set({
										multiple: 'multiple'
									});

								}

							});
						}
					}
				},
				drop: function (target, info) {
					var store = Ext.create('Ext.data.Store', {
						fields: ['name', 'size', 'file', 'status']
					});

					Ext.Array.forEach(Ext.Array.from(info.files), function (file) {
						store.add({
							file: file,
							name: file.name,
							size: file.size,
							status: 'Ready'

						});
					});

					for (var i = 0; i < store.data.items.length; i++) {
						if (!(store.getData().getAt(i).data.status === "Uploaded")) {
							store.getData().getAt(i).data.status = "Uploading";
							store.getData().getAt(i).commit();

							var V_INV_NO = Ext.getCmp('W_INV_NO').getValue();
							var V_DOC_TYPE = '';
							if (Ext.getCmp('W_DOC_TYPE').getValue() == 'T') {
								V_DOC_TYPE = 'INV_ETC'
							} else {
								V_DOC_TYPE = 'COO';
							}
							var V_INVOICE_NO = Ext.getCmp('W_INVOICE_NO').getValue();
							var V_COMP_ID = Ext.getCmp('GCOMP_ID').getValue();
							var V_USR_ID = Ext.getCmp('GUSER_ID').getValue();

							var params = 'V_TYPE=I&V_INV_NO=' + V_INV_NO + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_INVOICE_NO=' + V_INVOICE_NO + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

							var xhr = new XMLHttpRequest();
							var fd = new FormData();
							fd.append("serverTimeDiff", 0);
							xhr.open("POST", 'sql/S_BL_DOC_SHARE_FILE_HSPF.jsp?' + params, false);
							fd.append('index', i);
							fd.append('file', store.getData().getAt(i).data.file);
							xhr.setRequestHeader("serverTimeDiff", 0);

							xhr.send(fd);
						}
					}

					var fileStore = Ext.getStore('FileStore');
					fileStore.removeAll();
					fileStore.load({
						params: {
							V_TYPE: 'S',
							V_COMP_ID: V_COMP_ID,
							V_INV_NO: Ext.getCmp('W_INV_NO').getValue(),
							V_DOC_TYPE: Ext.getCmp('W_DOC_TYPE').getValue(),
							V_INVOICE_NO: Ext.getCmp('W_INVOICE_NO').getValue(),
							V_USR_ID: V_USR_ID,
						},
						callback: function (records, operations, success) {
							Ext.toast({
								title: ' ',
								timeout: 1000,
								html: '파일첨부완료',
								style: 'text-align: center',
								align: 't',
								width: 130,
							});

							Ext.getCmp('fileName2').removeCls('my-text');
						}
					});
				},

				dragenter: function () {
					Ext.getCmp('fileName2').addCls('my-text');
				},

				dragleave: function () {
					Ext.getCmp('fileName2').removeCls('my-text');
				},
			},],
		}, {
			flex: 1,
			xtype: 'gridpanel',
			title: 'My Grid Panel',
			id: 'fileGrid',
			style: 'border: 1px solid lightgray; padding: 5px;',
			tbar: [{
				id: 'fileDelBtn',
				text: '',
				margin: '0 3 0 0',
				glyph: 'xf056@FontAwesome',
				iconCls: 'grid-del-btn',
			}, {
				xtype: 'label',
				flex: 1,
				dock: 'bottom',
				margin: '3 0 0 15',
				text: '※ Double click the file name to start downloading'
			}, {
				xtype: 'container',
				flex: 1
			}, {
				xtype: 'button',
				id: 'fileDownBtn',
				margin: '0 3 0 0',
				text: 'Download Selection',
				style: 'background-color: white; border: 0.5px solid #3367d6;',
				cls: 'blue-btn',
			},],

			store: 'FileStore',
			bodyBorder: false,
			header: false,
			columnLines: true,
			columns: [{
				xtype: 'rownumberer',
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'V_TYPE',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				hidden: true
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'INV_NO',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				text: 'INV_NO',
				hidden: true,
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'INV_SEQ',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				text: 'INV_SEQ',
				hidden: true,
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'DOC_TYPE',
				align: 'center',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				text: 'Shipping Document Type',
				width: 200,
				//hidden : true,
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'FILE_NAME',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				text: 'File Name',
				flex: 1
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'INSRT_DT',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				text: 'Upload Date',
				width: 160,
			}, {
				xtype: 'gridcolumn',
				dataIndex: 'FILE_IN_SYSTEM_NM',
				style: 'font-size: 12px; text-align: center; font-weight: bold;',
				text: '파일명(hidden)',
				hidden: true
			},],
			selModel: {
				selType: 'checkboxmodel',
				listeners: {
					select: function (rowmodel, record, index, eOpts) {
						record.set('V_TYPE', 'R');
					},
					deselect: function (rowmodel, record, index, eOpts) {
						record.set('V_TYPE', '');
					}
				},
				mode: 'MULTI'
			},
		}],
	listeners: {
		close: function (panel, eOpts) {
			panel.reference.set(Ext.getCmp('W_CNT_NM').getValue(), Ext.getCmp('fileGrid').getStore().data.length);
		},
		scope: this
	},
});