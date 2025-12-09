import { AbilityConstant, appRecovery, UIAbility, Want } from '@kit.AbilityKit';
import {  window } from '@kit.ArkUI';
import { BusinessError, emitter,  } from '@kit.BasicServicesKit';
import { EVENT_ID } from 'common/src/main/ets/enums/EventId';

export default class ProductAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    // 一个在故障发生后，能将应用重启恢复到故障之前的状态的功能
    appRecovery.enableAppRecovery(
      appRecovery.RestartFlag.RESTART_WHEN_APP_FREEZE,
      appRecovery.SaveOccasionFlag.SAVE_WHEN_ERROR,
      appRecovery.SaveModeFlag.SAVE_WITH_FILE
    );
  }

  onDestroy(): void | Promise<void> {
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/index', (err) => {
      if (err.code) {
        return;
      }
      windowStage.getMainWindow()
        .then((windowsClass: window.Window) => {

          windowsClass.setWindowLayoutFullScreen(true)
            .then(() => {
            })
            .catch((err: BusinessError) => {
            })
          /**
           * 暂时禁用状态栏和导航栏，等系统优化后删除
           */
          windowsClass.setWindowSystemBarEnable([]);
        })

    });
  }

  onWindowStageDestroy(): void {

  }


}