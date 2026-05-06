using System;
using System.Collections.Generic;
using System.Text;

namespace Hephae_Client_Library.Models
{
    public class Chat
    {
        public string Sender { get; set; } 
        public string Reciever { get; set; }
        public string ContentString { get; set; }
        public object Content { get; set; } 
    }
}
