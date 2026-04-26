namespace Hephae_Client
{
    public partial class App : Application
    {
        public App()
        {
            InitializeComponent();
        }

        protected override Window CreateWindow(IActivationState? activationState)
        {
            return new Window(new NavigationPage(new Hephae.Client.UI.Generated.Pages.EntitiesPage()));
        }
    }
}
