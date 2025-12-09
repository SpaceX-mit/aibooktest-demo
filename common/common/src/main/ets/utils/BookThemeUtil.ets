
/**
 * 绘本主题工具
 */
class BookThemeUtil {


  //获取主题颜色值
  getThemeColorValue(themeTitle: string): string {
    let colorValue = '#FF5A7E'
    if (themeTitle.toLowerCase().includes('cognitive')) {
      colorValue = '#FE9900'
    } else if (themeTitle.toLowerCase().includes('social')) {
      colorValue = '#F1D222'
    } else if (themeTitle.toLowerCase().includes('early')) {
      colorValue = '#01A2FF'
    }
    return colorValue
  }

  //获取主题显示名称
  getThemeTileNameResourceStr(themeTitle: string): string {
    let textResource:ResourceStr = themeTitle
    try {
      if (themeTitle.toLowerCase().includes('cognitive')) {
        textResource = getContext().resourceManager.getStringSync($r('app.string.theme_cognitive'))
      } else if (themeTitle.toLowerCase().includes('social')) {
        textResource = getContext().resourceManager.getStringSync($r('app.string.theme_social'))
      } else if (themeTitle.toLowerCase().includes('early')) {
        textResource = getContext().resourceManager.getStringSync($r('app.string.theme_early_learning'))
      } else if (themeTitle.toLowerCase().includes('emotional')) {
        textResource = getContext().resourceManager.getStringSync($r('app.string.theme_emotional'))
      }
    } catch (error) {

    }
    return textResource
  }
}

export const bookThemeUtil = new BookThemeUtil()