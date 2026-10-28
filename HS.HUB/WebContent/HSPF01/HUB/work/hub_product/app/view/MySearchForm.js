/*
 * 제품소개 및 제안 검색조건
 */
Ext.define('HUB_PRODUCT.view.MySearchForm', {
    extend: 'Ext.form.Panel',
    alias: 'widget.mysearchform',

    requires: [
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
        'Ext.form.field.Date',
        'Ext.form.field.ComboBox'
    ],

    cls: 'hub-search',
    header: false,
    layout: 'auto',
    bodyPadding: 10,

    items: [{
        xtype: 'fieldset',
        title: '검색조건',
        layout: { type: 'vbox', align: 'stretch', padding: 6 },
        items: [
            {
                xtype: 'fieldcontainer',
                layout: { type: 'hbox', align: 'stretch' },
                items: [
                    {
                        xtype: 'datefield',
                        id: 'V_DT_FR',
                        fieldLabel: '등록일자',
                        labelWidth: 70,
                        width: 200,
                        format: 'Y-m-d',
                        listeners: {
                            render: function (f) {
                                f.setValue(Ext.Date.add(new Date(), Ext.Date.MONTH, -3));
                            }
                        }
                    },
                    {
                        xtype: 'datefield',
                        id: 'V_DT_TO',
                        fieldLabel: '~',
                        labelWidth: 14,
                        width: 150,
                        format: 'Y-m-d',
                        listeners: {
                            render: function (f) { f.setValue(new Date()); }
                        }
                    },
                    {
                        xtype: 'combobox',
                        id: 'V_STAT_CD',
                        margin: '0 0 0 24',
                        fieldLabel: '상태',
                        labelWidth: 50,
                        width: 200,
                        editable: false,
                        displayField: 'DTL_NM',
                        valueField: 'DTL_CD',
                        value: 'T',
                        store: HubUtil.codeStore('PROP_STAT', true)
                    },
                    {
                        xtype: 'textfield',
                        id: 'V_SRC_NO',
                        margin: '0 0 0 24',
                        fieldLabel: '소싱번호',
                        labelWidth: 70,
                        width: 200,
                        emptyText: 'SR2608xxxx',
                        name: 'search_field'
                    },
                    {
                        xtype: 'textfield',
                        id: 'V_KEYWORD',
                        margin: '0 0 0 24',
                        fieldLabel: '검색어',
                        labelWidth: 55,
                        flex: 1,
                        minWidth: 220,
                        emptyText: '제안번호 / 제품명 / 공급사 / 제안내용',
                        name: 'search_field'
                    }
                ]
            }
        ]
    }]
});
