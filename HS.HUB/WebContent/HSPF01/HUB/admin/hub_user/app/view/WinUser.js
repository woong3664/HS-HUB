/*
 * 계정 추가 / 정보 수정 팝업
 *
 *   추가 : 권한(기술/공급사) -> 아이디(중복확인) -> 이름 / 거래처 / 휴대폰 / 이메일
 *          기술팀 거래처는 00007 고정. 공급사는 거래처 검색으로 고른다.
 *          초기 비밀번호는 1234 다.
 *   수정 : 아이디/권한/부서는 바꾸지 않는다. 거래처는 공급사 계정만 바꿀 수 있다.
 */
Ext.define('HUB_USER.view.WinUser', {
    extend: 'Ext.window.Window',
    alias: 'widget.winuser',

    requires: [
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
        'Ext.form.field.Hidden',
        'Ext.form.field.Checkbox',
        'Ext.form.field.ComboBox',
        'Ext.form.RadioGroup'
    ],

    cls: 'hub-win',
    modal: true,
    width: 560,
    layout: 'fit',
    closeAction: 'destroy',

    config: {
        /* null 이면 추가, 있으면 수정 */
        record: null
    },

    TECH_BP_CD: '00007',
    TECH_BP_NM: '(주)화승코퍼레이션',

    initComponent: function () {
        var me = this;
        var isNew = !me.getRecord();

        me.title = isNew ? '계정 추가' : '사용자 정보 수정';

        me.items = [{
            xtype: 'form',
            bodyPadding: 14,
            defaults: { labelWidth: 90, anchor: '100%' },
            layout: 'anchor',
            items: [
                {
                    xtype: 'radiogroup',
                    itemId: 'grpRadio',
                    fieldLabel: '권한',
                    hidden: !isNew,
                    columns: 2,
                    width: 300,
                    items: [
                        { boxLabel: '기술', name: 'V_GRP', inputValue: 'TECH', checked: true },
                        { boxLabel: '공급사', name: 'V_GRP', inputValue: 'SUPP' }
                    ],
                    listeners: {
                        change: function () { me.onGrpChange(); }
                    }
                },
                {
                    xtype: 'displayfield',
                    itemId: 'grpDisp',
                    fieldLabel: '권한',
                    hidden: isNew
                },
                {
                    xtype: 'fieldcontainer',
                    fieldLabel: '아이디',
                    cls: isNew ? 'hub-required' : '',
                    layout: { type: 'hbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textfield',
                            name: 'V_USR_ID',
                            flex: 1,
                            readOnly: !isNew,
                            cls: isNew ? '' : 'hub-readonly',
                            maxLength: 30,
                            enforceMaxLength: true,
                            fieldStyle: 'text-transform:uppercase',
                            emptyText: '영문/숫자/_ 4~30자',
                            listeners: {
                                change: function () { me.idChecked = null; }
                            }
                        },
                        {
                            xtype: 'button',
                            itemId: 'chkIdBtn',
                            text: '중복확인',
                            margin: '0 0 0 6',
                            width: 90,
                            hidden: !isNew,
                            handler: function () { me.checkId(); }
                        }
                    ]
                },
                {
                    xtype: 'textfield',
                    name: 'V_USR_NM',
                    fieldLabel: '이름',
                    cls: 'hub-required',
                    maxLength: 70,
                    enforceMaxLength: true
                },
                {
                    xtype: 'fieldcontainer',
                    itemId: 'bpBox',
                    fieldLabel: '거래처',
                    layout: { type: 'hbox', align: 'stretch' },
                    items: [
                        { xtype: 'hiddenfield', name: 'V_BP_CD' },
                        {
                            xtype: 'textfield',
                            name: 'BP_DISP',
                            flex: 1,
                            readOnly: true,
                            cls: 'hub-readonly',
                            submitValue: false
                        },
                        {
                            xtype: 'button',
                            itemId: 'bpBtn',
                            text: '검색',
                            margin: '0 0 0 6',
                            width: 80,
                            glyph: 'xf002@FontAwesome',
                            handler: function () { me.pickBp(); }
                        }
                    ]
                },
                {
                    xtype: 'displayfield',
                    itemId: 'deptDisp',
                    fieldLabel: '부서',
                    hidden: true
                },
                {
                    xtype: 'textfield',
                    name: 'V_HAND_TEL',
                    fieldLabel: '휴대폰',
                    maxLength: 20,
                    enforceMaxLength: true,
                    emptyText: '010-0000-0000'
                },
                {
                    xtype: 'textfield',
                    name: 'V_TEL_NO',
                    fieldLabel: '전화',
                    maxLength: 20,
                    enforceMaxLength: true
                },
                {
                    xtype: 'textfield',
                    name: 'V_EMAIL',
                    fieldLabel: '이메일',
                    vtype: 'email',
                    maxLength: 300,
                    enforceMaxLength: true
                },
                {
                    xtype: 'checkbox',
                    name: 'V_USR_USE_YN',
                    fieldLabel: '사용여부',
                    boxLabel: '사용',
                    inputValue: 'Y',
                    uncheckedValue: 'N',
                    checked: true,
                    hidden: isNew
                },
                {
                    xtype: 'component',
                    hidden: !isNew,
                    margin: '6 0 0 0',
                    style: 'font-size:12px;color:#74819a',
                    html: '초기 비밀번호는 1234 입니다. 로그인 후 비밀번호를 바꾸도록 안내하세요.'
                }
            ]
        }];

        me.buttons = [
            {
                text: '저장',
                width: 100,
                cls: 'hub-btn-ok',
                handler: function () { me.doSave(); }
            },
            {
                text: '닫기',
                width: 90,
                handler: function () { me.close(); }
            }
        ];

        me.callParent(arguments);
    },

    afterRender: function () {
        var me = this;
        me.callParent(arguments);

        var rec = me.getRecord();
        if (!rec) {
            me.onGrpChange();
            return;
        }

        var form = me.down('form').getForm();
        var grp = rec.get('GRP_CD');

        me.down('#grpDisp').setValue(HUB_USER.controller.MyController.grpBadge(grp) +
            ' <span style="color:#74819a">' + Ext.String.htmlEncode(rec.get('ROLE_CD') || '') + '</span>');

        form.setValues({
            V_USR_ID: rec.get('USR_ID'),
            V_USR_NM: rec.get('USR_NM'),
            V_BP_CD: rec.get('BP_CD'),
            BP_DISP: me.bpText(rec.get('BP_CD'), rec.get('BP_NM')),
            V_HAND_TEL: rec.get('HAND_TEL'),
            V_TEL_NO: rec.get('TEL_NO'),
            V_EMAIL: rec.get('EMAIL'),
            V_USR_USE_YN: rec.get('USE_YN') === 'Y'
        });

        if (rec.get('DEPT_CD')) {
            var dept = me.down('#deptDisp');
            dept.setValue(Ext.String.htmlEncode(rec.get('DEPT_CD') + ' ' + (rec.get('DEPT_NM') || '')));
            dept.show();
        }

        // 거래처는 공급사 계정만 바꾼다. 구매/기술팀은 소속이 고정이다.
        me.down('#bpBtn').setHidden(grp !== 'SUPP');
    },

    bpText: function (cd, nm) {
        return cd ? cd + ' ' + (nm || '') : '';
    },

    getGrp: function () {
        var v = this.down('#grpRadio').getValue();
        return v ? v.V_GRP : null;
    },

    /* 기술팀은 거래처 00007 고정 */
    onGrpChange: function () {
        var me = this;
        var form = me.down('form').getForm();
        var tech = me.getGrp() === 'TECH';

        form.setValues({
            V_BP_CD: tech ? me.TECH_BP_CD : '',
            BP_DISP: tech ? me.bpText(me.TECH_BP_CD, me.TECH_BP_NM) : ''
        });
        me.down('#bpBtn').setHidden(tech);
    },

    pickBp: function () {
        var me = this;
        var win = Ext.create('HUB_USER.view.WinBp');
        win.onPick = function (rec) {
            me.down('form').getForm().setValues({
                V_BP_CD: rec.get('BP_CD'),
                BP_DISP: me.bpText(rec.get('BP_CD'), rec.get('BP_NM'))
            });
            // 공급사 계정의 이름은 보통 거래처명이다. 비어 있을 때만 채워준다.
            var nm = me.down('[name=V_USR_NM]');
            if (!nm.getValue()) { nm.setValue(rec.get('BP_NM')); }
        };
        win.show();
    },

    normId: function () {
        return (this.down('[name=V_USR_ID]').getValue() || '').trim().toUpperCase();
    },

    checkId: function (next) {
        var me = this;
        var id = me.normId();

        if (!/^[A-Z0-9_]{4,30}$/.test(id)) {
            Ext.Msg.alert('확인', '아이디는 영문/숫자/_ 4~30자로 입력하세요.');
            return;
        }

        HubUtil.action({
            url: 'sql/HUB_USER.jsp',
            mask: me,
            successMsg: next ? false : undefined,
            params: { V_TYPE: 'CHK_ID', V_USR_ID: id },
            success: function () {
                me.idChecked = id;
                if (next) { next(); }
            }
        });
    },

    /* 처리 후 목록 갱신 콜백. 컨트롤러가 넣어준다. */
    onDone: Ext.emptyFn,

    doSave: function () {
        var me = this;
        var isNew = !me.getRecord();
        var form = me.down('form').getForm();
        var v = form.getValues();

        if (!form.isValid()) {
            Ext.Msg.alert('확인', '입력값을 확인하세요.');
            return;
        }
        if (!(v.V_USR_NM || '').trim()) {
            Ext.Msg.alert('확인', '이름은 필수입니다.');
            return;
        }
        if (isNew && !v.V_BP_CD) {
            Ext.Msg.alert('확인', '거래처를 선택하세요.');
            return;
        }

        var params = {
            V_TYPE: isNew ? 'INSERT' : 'UPDATE',
            V_GRP: isNew ? me.getGrp() : '',
            V_USR_ID: me.normId(),
            V_USR_NM: v.V_USR_NM.trim(),
            V_BP_CD: v.V_BP_CD || '',
            V_HAND_TEL: v.V_HAND_TEL || '',
            V_TEL_NO: v.V_TEL_NO || '',
            V_EMAIL: v.V_EMAIL || '',
            V_USR_USE_YN: v.V_USR_USE_YN === 'N' ? 'N' : 'Y'
        };

        var save = function () {
            HubUtil.action({
                url: 'sql/HUB_USER.jsp',
                mask: me,
                confirm: isNew
                    ? '[' + params.V_USR_ID + '] 계정을 생성하시겠습니까?'
                    : '[' + params.V_USR_ID + '] 정보를 저장하시겠습니까?',
                successMsg: isNew ? false : undefined,
                params: params,
                success: function (res) {
                    me.onDone(params.V_USR_ID);
                    me.close();
                    if (isNew) {
                        HUB_USER.controller.MyController.showTempPw(params.V_USR_ID, res.tempPw, '계정이 생성되었습니다.');
                    }
                }
            });
        };

        // 추가는 중복확인을 거친다. 확인 후 아이디를 바꿨으면 다시 확인한다.
        if (isNew && me.idChecked !== params.V_USR_ID) {
            me.checkId(save);
        } else {
            save();
        }
    }
});
