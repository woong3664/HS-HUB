Ext.define('M_IV_LOC_FNS_TOT_HSPF.view.WinBpPop', {
	extend : 'Ext.window.Window',
	alias : 'widget.winBppop',

	requires: [
        'M_IV_LOC_FNS_TOT_HSPF.view.WinBpPopViewModel',
        'Ext.form.FieldSet',
        'Ext.form.field.Date',
        'Ext.grid.Panel',
        'Ext.view.Table',
        'Ext.grid.column.RowNumberer',
        'Ext.grid.column.Date',
        'Ext.grid.column.Number',
        'Ext.form.field.Number',
        'Ext.selection.CheckboxModel',
        'Ext.grid.plugin.Exporter',
        'Ext.grid.plugin.RowEditing',
        'Ext.button.Button'
    ],

	viewModel : {
		type : 'winbppop'
	},
	height : 500,
	width : 600,
	title : '■ 업체등록',
	modal : true,
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	items : [ {
		flex : 1,
		xtype : 'gridpanel',
		title : 'My Grid Panel',
		id : 'bpGrid',
		style : 'border: 1px solid lightgray; padding: 5px;',
		tbar : [ {
			id : 'w_bpAddBtn',
			text : '',
			margin : '0 3 0 0',
			glyph : 'xf055@FontAwesome',
			iconCls : 'grid-add-btn',
		}, {
			id : 'w_bpDelBtn',
			text : '',
			margin : '0 3 0 0',
			glyph : 'xf056@FontAwesome',
			iconCls : 'grid-del-btn',
			//hidden : true
		}, {
			id : 'w_bpSaveBtn',
			xtype : 'button',
			glyph : 'xf0c7@FontAwesome',
			iconCls : 'grid-save-btn',
			margin : '0 3 0 0',
		}, {
			xtype : 'container',
			flex : 1
		} ],

		store : 'PopStore',
		bodyBorder : false,
		header : false,
		columnLines : true,
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'V_TYPE',
			text : 'V_TYPE',
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'USR_ID',
			style : 'text-align: center; font-weight: bold;',
			text : 'USR_ID',
			width : 100,
			hidden : true,
		}, {
            xtype: 'gridcolumn',
            style: 'font-size: 12px; text-align: center; font-weight: bold;',
            width: 114,
            dataIndex: 'BP_CD',
            text: '업체코드',
        },
        {
            xtype: 'gridcolumn',
            style: 'font-size: 12px; text-align: center; font-weight: bold; color: #3367d6',
            width: 300,
            dataIndex: 'BP_NM',
            text: '업체명',
            editor: {
            	matchFieldWidth: false,
                xtype: 'combobox',
                valueField: 'M_BP_CD',
                displayField: 'M_BP_NM',
                enableRegEx: true,
                minChars: 2,
                queryMode: 'local',
                allowBlank: false,
                store: 'WinMBpPopStore',
              	listConfig: {
                    itemTpl: [
                        '<div>{M_BP_NM} ({M_BP_CD})</div>'
                    ]
                },
                listeners : {
                    beforequery: function(record){  
                        record.query = new RegExp(record.query, 'i');
                        record.forceAll = true;
                    },
                    change: function(field, newValue, oldValue, eOpts) {
                    	var gridRecord = Ext.getCmp('bpGrid').getSelectionModel().getSelection();
                    	gridRecord[0].set('BP_CD', field.value);
                    }
                }
            },
            renderer: function(value, metaData, record, rowIndex, colIndex, store, view) {
                if(Ext.data.StoreManager.lookup('WinMBpPopStore').findRecord('M_BP_CD',value) !==null)
                {
                    return Ext.data.StoreManager.lookup('WinMBpPopStore').findRecord('M_BP_CD',value).get('M_BP_NM');
                }
                return value;
            },
        }, ],
		selModel : {
			selType : 'checkboxmodel',
			listeners : {
			},
			mode : 'MULTI'
		},
		plugins : [ {
			ptype : 'gridexporter'
		}, {
			ptype : 'cellediting',
			clicksToEdit : 1,
			listeners : {
				beforeedit: function (e, editor) {
					var rec = editor.record.data;
					var field = editor.field;
					
					if(rec.V_TYPE != 'BP_I'){
						return false;
					}
			    	
			        return true;
			    },
			}
		}, {
	        ptype: 'clipboard',
	    }, ],
	} ]

});