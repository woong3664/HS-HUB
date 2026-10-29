/*
 * 사용자 관리 검색조건
 *   권한 : 전체(기본) / 구매 / 기술 / 공급사
 *   사용여부 : 사용(기본) / 전체 / 사용안함
 */
Ext.define('HUB_USER.view.MySearchForm', {
    extend: 'Ext.form.Panel',
    alias: 'widget.mysearchform',

    requires: [
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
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
                        xtype: 'combobox',
                        id: 'V_GRP',
                        fieldLabel: '권한',
                        labelWidth: 40,
                        width: 170,
                        editable: false,
                        queryMode: 'local',
                        displayField: 'NM',
                        valueField: 'CD',
                        value: 'ALL',
                        store: {
                            fields: ['CD', 'NM'],
                            data: [
                                { CD: 'ALL',  NM: '전체' },
                                { CD: 'BUY',  NM: '구매' },
                                { CD: 'TECH', NM: '기술' },
                                { CD: 'SUPP', NM: '공급사' }
                            ]
                        }
                    },
                    {
                        xtype: 'combobox',
                        id: 'V_USE_YN',
                        margin: '0 0 0 24',
                        fieldLabel: '사용여부',
                        labelWidth: 60,
                        width: 170,
                        editable: false,
                        queryMode: 'local',
                        displayField: 'NM',
                        valueField: 'CD',
                        value: 'Y',
                        store: {
                            fields: ['CD', 'NM'],
                            data: [
                                { CD: 'ALL', NM: '전체' },
                                { CD: 'Y',   NM: '사용' },
                                { CD: 'N',   NM: '사용안함' }
                            ]
                        }
                    },
                    {
                        xtype: 'textfield',
                        id: 'V_KEYWORD',
                        margin: '0 0 0 24',
                        fieldLabel: '검색어',
                        labelWidth: 55,
                        flex: 1,
                        minWidth: 220,
                        emptyText: '아이디 / 이름 / 거래처코드 / 거래처명 / 이메일',
                        name: 'search_field'
                    }
                ]
            }
        ]
    }]
});
