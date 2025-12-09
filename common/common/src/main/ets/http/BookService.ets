import { httpClient, CustomResponse } from './HttpClient'
import { BusinessError } from '@ohos.base';
import {
  BookMarketListResponse,
  ThemeListResponse } from './ApiModel'
import { URL_PATH } from '../enums';


class BookService {

  /**
   * 获取主题列表
   * @returns
   */
  async requestThemeList(): Promise<CustomResponse<ThemeListResponse>> {
    return new Promise<CustomResponse<ThemeListResponse>>((resolve, reject) => {
      httpClient.get<ThemeListResponse>(URL_PATH.THEME_LIST, null,  {cache:true})
        .then((res: CustomResponse<ThemeListResponse>) => {
          resolve(res)
        })
        .catch((err: BusinessError) => {
          reject(err);
        })
    });
  }

  /**
   * 获取主题下绘本排行榜
   * @returns
   */
  async requestThemeBookTopKList(themeId:number): Promise<CustomResponse<BookMarketListResponse>> {
    return new Promise<CustomResponse<BookMarketListResponse>>((resolve, reject) => {
      httpClient.get<BookMarketListResponse>(URL_PATH.THEME_BOOK_TOPK_LIST, { "themeId": themeId },  {cache:true})
        .then((res: CustomResponse<BookMarketListResponse>) => {
          resolve(res)
        })
        .catch((err: BusinessError) => {
          reject(err);
        })
    });
  }


  /**
   * 获取主题下绘本列表
   * @returns
   */
  async requestThemeBookList(themeId:number, page:number,size:number): Promise<CustomResponse<BookMarketListResponse>> {
    return new Promise<CustomResponse<BookMarketListResponse>>((resolve, reject) => {
      httpClient.get<BookMarketListResponse>(URL_PATH.THEME_BOOK_LIST, { "themeId": themeId, "page": page, "size": size })
        .then((res: CustomResponse<BookMarketListResponse>) => {
          resolve(res)
        })
        .catch((err: BusinessError) => {
          reject(err);
        })
    });
  }

}

export const bookService = new BookService();
