import axios, {
  type AxiosInstance,
  type AxiosResponse,
  type AxiosRequestConfig,
  isAxiosError
} from '@ohos/axios';
import { JSON } from '@kit.ArkTS';

const TIMEOUT = 60000;


export interface CustomRequestConfig extends AxiosRequestConfig {
  // 可以在这里扩展自定义的配置
}

/**
 * @description 自定义响应体结构
 * @template T - 响应数据的具体类型
 */
export interface CustomResponse<T = any> {
  /** http 请求成功【注意：不代表后台服务处理成功】 */
  isSuccess: boolean;
  /** 响应状态码，一般 200 表示成功，具体看接口服务的约定 */
  statusCode: number;
  /** 响应消息 */
  message: string;
  /** 响应数据 */
  data: T | null;
  /** 用于错误处理,翻译对应的message */
  code?:number
}

export class HttpClient {
  private axiosInstance: AxiosInstance;
  private token:string = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiMzc5OTE0MTgxOTYyMzcxMDcyIiwiY291bnRyeSI6IkNITiIsImFnZV9yYW5nZSI6IjgrIiwibGFuZ3VhZ2UiOiJ6aC1jbiIsImxvZ2luX2F0IjoiMTc2NDgxMzM2NiIsImlzcyI6ImNuLWp3azEtNTkyIiwiZXhwIjoxNzcwMzQwMTQ2LCJpYXQiOjE3NjUxNTYxNDZ9.ousWxy7234wIldlO8bXNkjjvunIzaLrYX5VBiW_zzgw"
  private baseUrl:string = "https://api-cn.plimptonline.com"

  constructor(url:string) {
    this.setBaseUrl(this.baseUrl)
  }

  setBaseUrl(url:string) {
    this.axiosInstance = axios.create({
      baseURL: url,
      timeout: TIMEOUT,
      connectTimeout: TIMEOUT,
      readTimeout: TIMEOUT,
      async: true,
      headers: {
        'Content-Type': 'application/json;charset=UTF-8'
      }
    });

    this.setupInterceptors();
  }

  private async _request<T>(config: CustomRequestConfig): Promise<CustomResponse<T>> {
    try {
      // 这里传入的 config 是 axios 兼容的
      const response: AxiosResponse<T> = await this.axiosInstance.request(config);

      // 将 AxiosResponse 转换为 CustomResponse
      return {
        isSuccess: true,
        statusCode: response.status,
        message: response.statusText,
        data: response.data,
      };
    } catch (error) {
      let statusCode = -1;
      let message = 'Unknown error occurred.';
      let code = -1
      if (isAxiosError(error)) {
        // Axios 错误处理
        message = error.message;

        if (error.response) {
          // 服务器返回了错误响应 (4xx, 5xx)
          statusCode = error.response.status;
          message = error.response.data?.message || error.message; // 尝试从响应体获取错误信息
          code = error.response.data?.code || -1
        } else if (error.request) {
          // 请求已发出，但没有收到响应 (网络问题)
          message = 'Network error, no response received.';
        }
      } else if (error instanceof Error) {
        // 其他 JavaScript 运行时错误
        message = error.message;
      }

      console.info('AIBOOK_Http', `[Request]-Failed:${this.baseUrl + " "+ config.url}, [Error]:${JSON.stringify( {
        isSuccess: false,
        statusCode: statusCode,
        message: message,
        code:error?.response?.data?.code || -1
      })}`)
      // 将错误统一包装为 CustomResponse
      return {
        isSuccess: false,
        statusCode: statusCode,
        message: message,
        data: null,
        code
      };
    }
  }

  public get<T>(url: string, params?: object, config?: CustomRequestConfig): Promise<CustomResponse<T>> {
    return this._request<T>({ ...config, url, method: 'GET', params });
  }

  private setupInterceptors() {
    // 请求拦截器
    this.axiosInstance.interceptors.request.use(
      (config) => {
        const token = this.token;
        if (token) {
          config.headers.Authorization = `Bearer ${token}`;
        }
        return config;
      },
      (error) => {
        // 对请求错误做些什么
        return Promise.reject(error);
      }
    );
  }
}

export const httpClient = new HttpClient("");
