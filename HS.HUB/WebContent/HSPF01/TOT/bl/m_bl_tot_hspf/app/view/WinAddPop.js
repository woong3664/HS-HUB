Ext.define('M_BL_TOT_HSPF.view.WinAddPop', {
	extend : 'Ext.window.Window',
	alias : 'widget.winaddpop',

	requires: [
        'M_BL_TOT_HSPF.view.WinAddPopViewModel',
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
		type : 'winaddpop'
	},
	height : 400,
	width : 750,
	title : '잔량 추가',
	modal : true,
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	items : [ {
		flex : 1,
		xtype : 'gridpanel',
		title : 'My Grid Panel',
		id : 'addGrid',
		style : 'border: 1px solid lightgray; padding: 5px;',
		tbar : [ {
			id : 'w_addSaveBtn',
			xtype : 'button',
			glyph : 'xf0c7@FontAwesome',
			iconCls : 'grid-save-btn',
			margin : '0 3 0 0',
		}, {
			xtype : 'container',
			flex : 1
		} ],
		store : 'AddStore',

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
			dataIndex : 'A_PO_NO',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			text : '발주번호',
			width : 220,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'A_PO_SEQ',
			align : 'end',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			text : '발주순번',
			width : 90,
		}, {
			xtype : 'numbercolumn',
			dataIndex : 'A_QTY',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			align : 'end',
			text : '총 수량',
			width : 130,
			format : '0,000.00',
		}, {
			xtype : 'numbercolumn',
			dataIndex : 'ADD_QTY',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			align : 'end',
			text : '추가 수량',
			width : 130,
			format : '0,000.00',
			editor: {
	        	xtype: 'textfield',
	        },
	    }, {
			xtype : 'numbercolumn',
			dataIndex : 'V_TOT_QTY',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			align : 'end',
			text : '합계 수량',
			width : 130,
			format : '0,000.00'
	    } ],
	    plugins : [ {
			ptype : 'gridexporter'
		}, {
			ptype : 'gridfilters'
		}, {
			ptype : 'cellediting',
			clicksToEdit : 1,
			listeners : {

				afteredit : function(e) {
					var rec = e.grid.getSelection()[0];
					var val = e.context.value;

					var addQTY = Number(rec.get('A_QTY')) + Number(rec.get('ADD_QTY'));
					rec.set('V_TOT_QTY', addQTY);
				},
			}
		} ]
	}]

});