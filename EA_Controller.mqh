// 控制层：唯一协调入口，负责把界面命令、策略信号、执行动作串起来
#ifndef __EA_CONTROLLER_MQH__
#define __EA_CONTROLLER_MQH__
#include "EA_Defines.mqh"
#include "EA_Signals.mqh"
#include "EA_Trade.mqh"
#include "EA_UI.mqh"
// 控制器状态
double riskPercent_风险百分比 = 2.0;
int    maxLayers_最大层数 = 3;
string logLine_日志行[4];
int    lastSignal_上次信号 = 0;
int    lastStrength_上次强度 = 0;
// 写入滚动日志：最新的排第一行
void EA_Log(const string msg_内容)
  {
   for(int i_序号 = 3; i_序号 > 0; i_序号--)
      logLine_日志行[i_序号] = logLine_日志行[i_序号 -1];
   logLine_日志行[0] = TimeToString(TimeCurrent(), TIME_MINUTES) + " " + msg_内容;
   UI_SetText(CTRL_LOG1, logLine_日志行[0]);
   UI_SetText(CTRL_LOG2, logLine_日志行[1]);
   UI_SetText(CTRL_LOG3, logLine_日志行[2]);
   UI_SetText(CTRL_LOG4, logLine_日志行[3]);
  }
// 读输入框里的手数，非法值回落到最小手数
double EA_ReadLots()
  {
   double lots_手数 = StrToDouble(ObjectGetString(0, CTRL_LOTS_EDIT, OBJPROP_TEXT));
   double minLot_最小手数 = MarketInfo(Symbol(), MODE_MINLOT);
   if(minLot_最小手数 <= 0)
      minLot_最小手数 = 0.01;
   if(lots_手数 < minLot_最小手数)
      lots_手数 = minLot_最小手数;
   return(NormalizeDouble(lots_手数, 2));
  }
// 刷新信号区：文案与颜色一起更新
void EA_UpdateSignalArea()
  {
   if(lastSignal_上次信号 > 0)
     {
      UI_SetText(CTRL_SIGNAL, "信号  做多");
      UI_SetTextColor(CTRL_SIGNAL, PANEL_CLR_BUY);
     }
   else
      if(lastSignal_上次信号 < 0)
        {
         UI_SetText(CTRL_SIGNAL, "信号  做空");
         UI_SetTextColor(CTRL_SIGNAL, PANEL_CLR_SELL);
        }
      else
        {
         UI_SetText(CTRL_SIGNAL, "信号  观望");
         UI_SetTextColor(CTRL_SIGNAL, PANEL_CLR_TXT2);
        }
   UI_SetText(CTRL_STRENGTH, "强度  " + IntegerToString(lastStrength_上次强度) + " / 100");
  }
// 处理界面命令：所有交易动作只在这里发生
void EA_HandleCommand()
  {
   if(pendingCmd_待处理命令 == CMD_NONE)
      return;
   int cmd_命令 = pendingCmd_待处理命令;
   pendingCmd_待处理命令 = CMD_NONE;
   if(cmd_命令 == CMD_BTN_ROLL)
     {
      UI_RollToggle();
      return;
     }
   if(cmd_命令 == CMD_BTN_CLOSE)
     {
      Exec_CloseAll();
      EA_Log("已执行全部平仓");
      return;
     }
   if(cmd_命令 == CMD_BTN_BUY || cmd_命令 == CMD_BTN_SELL)
     {
      if(Exec_CountPositions() >= maxLayers_最大层数)
        {
         EA_Log("风控拦截：持仓已达上限");
         return;
        }
      double lots_手数 = EA_ReadLots();
      int direction_方向 = (cmd_命令 == CMD_BTN_BUY) ? OP_BUY : OP_SELL;
      if(Exec_Open(direction_方向, lots_手数))
         EA_Log("开仓成功 " + DoubleToString(lots_手数, 2) + " 手");
      else
         EA_Log("开仓失败，检查点差与保证金");
     }
  }
// 重建面板后补回动态文字：DPI 变化、重新布局时调用
void EA_RefreshDynamic()
  {
   UI_SetText(CTRL_SYMBOL, Symbol() + "  " + EA_PeriodName());
   UI_SetText(CTRL_EQUITY, "净值 " + DoubleToString(AccountEquity(), 2));
   EA_UpdateSignalArea();
   UI_SetText(CTRL_POS, "持仓 " + IntegerToString(Exec_CountPositions()) + " 笔   上限 " + IntegerToString(maxLayers_最大层数) + " 层");
   UI_SetText(CTRL_RISK, "浮盈 " + DoubleToString(Exec_FloatingProfit(), 2) + "   风险上限 " + DoubleToString(AccountEquity()*riskPercent_风险百分比 / 100.0, 2));
   UI_SetText(CTRL_LOG1, logLine_日志行[0]);
   UI_SetText(CTRL_LOG2, logLine_日志行[1]);
   UI_SetText(CTRL_LOG3, logLine_日志行[2]);
   UI_SetText(CTRL_LOG4, logLine_日志行[3]);
  }
// 初始化：开事件开关、按当前 DPI 算缩放、建面板、写首条日志
void EA_Init()
  {
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   ChartSetInteger(0, CHART_MOUSE_SCROLL, true);
   UI_ScaleUpdate();
   UI_Build();
   EA_RefreshDynamic();
   EA_Log("面板就绪");
  }
// 反初始化：删对象、恢复图表滚动
void EA_Deinit()
  {
   UI_Destroy();
   ChartSetInteger(0, CHART_MOUSE_SCROLL, true);
  }
// 行情跳动：仅在新 K 线时重算信号，避免每 tick 重复取指标
void EA_OnTick()
  {
   static datetime lastBar_上根K线 = 0;
   if(Time[0] == lastBar_上根K线)
     {
      EA_HandleCommand();
      return;
     }
   lastBar_上根K线 = Time[0];
   lastSignal_上次信号 = Stg_SignalMA(1, 8, 21);
   lastStrength_上次强度 = Stg_Strength();
   EA_UpdateSignalArea();
   EA_HandleCommand();
  }
// 定时器：分帧刷新数值区，四项轮流，避免同时写图
void EA_OnTimer()
  {
   static int cursor_刷新游标 = 0;
   cursor_刷新游标++;
   if(cursor_刷新游标 > 4)
      cursor_刷新游标 = 1;
   if(isRolled_是否折叠)
      return;
   if(cursor_刷新游标 == 1)
      UI_SetText(CTRL_SYMBOL, Symbol() + "  " + EA_PeriodName());
   if(cursor_刷新游标 == 2)
      UI_SetText(CTRL_EQUITY, "净值 " + DoubleToString(AccountEquity(), 2));
   if(cursor_刷新游标 == 3)
      UI_SetText(CTRL_POS, "持仓 " + IntegerToString(Exec_CountPositions()) + " 笔   上限 " + IntegerToString(maxLayers_最大层数) + " 层");
   if(cursor_刷新游标 == 4)
      UI_SetText(CTRL_RISK, "浮盈 " + DoubleToString(Exec_FloatingProfit(), 2) + "   风险上限 " + DoubleToString(AccountEquity()*riskPercent_风险百分比 / 100.0, 2));
  }
// 图表事件转发：先处理 DPI 变化，再把界面事件转成命令由控制器执行
void EA_OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      if(UI_ScaleUpdate())
        {
         UI_Build();
         if(isRolled_是否折叠)
           {
            isRolled_是否折叠 = false;
            UI_RollToggle();
           }
         EA_RefreshDynamic();
         ChartRedraw(0);
        }
      return;
     }
   UI_OnEvent(id, lparam, dparam, sparam);
   EA_HandleCommand();
  }
#endif
// 文件结束：EA_Controller
