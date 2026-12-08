/** Minimal Deno globals for editor type-checking of Supabase Edge Functions. */
declare namespace Deno {
  function serve(
    handler: (request: Request) => Response | Promise<Response>,
  ): void;

  namespace env {
    function get(key: string): string | undefined;
  }
}

declare module "https://esm.sh/@supabase/supabase-js@2.49.1" {
  // deno-lint-ignore no-explicit-any
  export function createClient(...args: any[]): any;
}

declare module "https://deno.land/x/denomailer@1.6.0/mod.ts" {
  // deno-lint-ignore no-explicit-any
  export class SMTPClient {
    // deno-lint-ignore no-explicit-any
    constructor(config: any);
    // deno-lint-ignore no-explicit-any
    send(mail: any): Promise<any>;
    close(): Promise<void>;
  }
}
