// 高级量化面板EA 入口文件：只负责生命周期与事件转发
#property strict
#property version   "1.00"
#property description "高级量化面板EA：多信号分发 + 风控手数 + 可拖动折叠面板"
#include "EA_Defines.mqh"
#include "EA_Signals.mqh"
#include "EA_Trade.mqh"
#include "EA_UI.mqh"
#include "EA_Controller.mqh"
// 初始化：建立面板并启动秒级定时器
int OnInit()
  {
   EA_Init();
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }
// 反初始化：销毁对象、停止定时器
void OnDeinit(const int reason)
  {
   EventKillTimer();
   EA_Deinit();
  }
// 行情跳动：驱动策略判定与风控
void OnTick()
  {
   EA_OnTick();
  }
// 定时器：驱动面板分帧刷新
void OnTimer()
  {
   EA_OnTimer();
  }
// 图表事件：统一转发给面板事件层
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   EA_OnChartEvent(id,lparam,dparam,sparam);
  }
// 文件结束：高级量化面板EA
