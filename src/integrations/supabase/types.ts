export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

export type Database = {
  offo: {
    Tables: {
      knowledge_base: {
        Row: {
          id: string;
          content: string;
          metadata: Json | null;
          created_at: string | null;
        };
        Insert: {
          id?: string;
          content: string;
          metadata?: Json | null;
          created_at?: string | null;
        };
        Update: {
          id?: string;
          content?: string;
          metadata?: Json | null;
          created_at?: string | null;
        };
        Relationships: [];
      };
      contact_submissions: {
        Row: {
          id: string;
          name: string;
          email: string;
          phone: string | null;
          project_type: string | null;
          message: string;
          created_at: string;
        };
        Insert: {
          id?: string;
          name: string;
          email: string;
          phone?: string | null;
          project_type?: string | null;
          message: string;
          created_at?: string;
        };
        Update: {
          id?: string;
          name?: string;
          email?: string;
          phone?: string | null;
          project_type?: string | null;
          message?: string;
          created_at?: string;
        };
        Relationships: [];
      };
      projects: {
        Row: {
          id: string;
          title: string;
          description: string;
          image: string;
          tags: string[];
          link: string;
          created_at: string;
        };
        Insert: {
          id?: string;
          title: string;
          description: string;
          image: string;
          tags?: string[];
          link: string;
          created_at?: string;
        };
        Update: {
          id?: string;
          title?: string;
          description?: string;
          image?: string;
          tags?: string[];
          link?: string;
          created_at?: string;
        };
        Relationships: [];
      };
    };
    Views: Record<string, never>;
    Functions: {
    };
    Enums: Record<string, never>;
    CompositeTypes: Record<string, never>;
  };
};
